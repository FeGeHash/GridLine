import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';
import '../api/news_service.dart';
import '../models/roster.dart';
import 'widget_refresh.dart';
import '../models/news_article.dart';
import '../../screens/article_viewer_screen.dart';

const breakingKey = 'breakingNewsSince';
final breakingEnabled = ValueNotifier(false);
String driverLabel(String id) {
  final d = f2Roster[id];
  return d == null ? id.replaceAll('_', ' ').toUpperCase() : '${d.$1} ${d.$2}';
}

bool breakingStory(NewsArticle a) => RegExp(
        r'\b(breaking|confirmed|announces?|signs?|penalty|disqualified|cancelled|postponed)\b',
        caseSensitive: false)
    .hasMatch(a.title);

final alertNavigator = GlobalKey<NavigatorState>();
final notifications = FlutterLocalNotificationsPlugin();
bool get supportsAlerts =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('gridline_monochrome'));
const job = 'gridline.driver.news';
const alertKey = 'driverNewsSince';
final alertsEnabled = ValueNotifier(false);

String normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp("[’']"), '')
    .replaceAll('ü', 'u')
    .replaceAll('é', 'e')
    .replaceAll(RegExp('[áâã]'), 'a')
    .replaceAll('ì', 'i')
    .replaceAll('í', 'i')
    .replaceAll('ö', 'o');
bool mentions(NewsArticle a, String id) {
  final name = normalize(f2Roster[id]?.$2 ?? id.split('_').last);
  if (name.isEmpty) return false;
  return RegExp(r'\b' + RegExp.escape(name) + r'\b')
      .hasMatch(normalize(a.title + ' ' + a.description));
}

List<NewsArticle> newStories(
        List<NewsArticle> feed, String id, int since, Set<String> seen) =>
    feed
        .where((a) =>
            mentions(a, id) &&
            !seen.contains(a.url) &&
            (a.publishedAt?.millisecondsSinceEpoch ?? 0) > since)
        .toList();

void openAlert(NotificationResponse response) {
  final url = response.payload;
  if (url != null && validArticle(url)) {
    alertNavigator.currentState?.push(
        MaterialPageRoute(builder: (_) => ArticleViewerScreen(url: url)));
  }
}

@pragma('vm:entry-point')
void checkDriverNews() {
  Workmanager().executeTask((task, data) async {
    if (task == widgetJob) {
      await refreshWeekend();
      return true;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final id = prefs.getString('favoriteDriverId');
    final since = prefs.getInt(alertKey);
    final breaking = prefs.getInt(breakingKey);
    if ((id == null || since == null) && breaking == null) return true;
    final feed = await NewsService().fetchNews();
    await prefs.reload();
    if (prefs.getInt(breakingKey) != breaking ||
        prefs.getInt(alertKey) != since ||
        prefs.getString('favoriteDriverId') != id) return true;
    final seen = (prefs.getStringList('seenNews') ?? []).toSet();
    final personal = id != null && since != null
        ? newStories(feed, id, since, seen)
        : <NewsArticle>[];
    final fresh = [
      ...personal,
      if (breaking != null)
        ...feed.where((a) =>
            !seen.contains(a.url) &&
            !personal.contains(a) &&
            (a.publishedAt?.millisecondsSinceEpoch ?? 0) > breaking &&
            breakingStory(a))
    ];
    if (fresh.isEmpty) return true;
    await notifications.initialize(settings: initSettings);
    final article = fresh.first;
    await notifications.show(
        id: 1,
        title: article.source +
            (fresh.length > 1
                ? '  •  +' + (fresh.length - 1).toString() + ' more'
                : ''),
        body: article.title,
        notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
                personal.isEmpty ? 'breaking_news' : 'driver_news',
                personal.isEmpty ? 'Breaking news' : 'Favorite driver news',
                importance: Importance.high,
                priority: Priority.high,
                styleInformation: BigTextStyleInformation(article.title))),
        payload: article.url);
    await prefs.setStringList(
        'seenNews', {...fresh.map((a) => a.url), ...seen}.take(250).toList());
    return true;
  });
}

Future<void> setupAlerts() async {
  if (!supportsAlerts) return;
  await notifications.initialize(
      settings: initSettings, onDidReceiveNotificationResponse: openAlert);
  await Workmanager().initialize(checkDriverNews);
  await Workmanager().registerPeriodicTask(widgetJob, widgetJob,
      frequency: const Duration(hours: 2),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected));
  final prefs = await SharedPreferences.getInstance();
  breakingEnabled.value = prefs.containsKey(breakingKey);
  alertsEnabled.value = prefs.containsKey(alertKey);
  final launch = await notifications.getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp == true &&
      launch?.notificationResponse != null)
    openAlert(launch!.notificationResponse!);
}

Future<bool> permission() async =>
    supportsAlerts &&
    await notifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission() ==
        true;
Future<void> toggleAlerts(bool value, {bool breaking = false}) async {
  final key = breaking ? breakingKey : alertKey;
  final prefs = await SharedPreferences.getInstance();
  if (value) {
    if (!await permission()) throw Exception('Notifications disabled');
    await Workmanager().registerPeriodicTask(job, job,
        frequency: const Duration(minutes: 30),
        constraints: Constraints(networkType: NetworkType.connected));
    await prefs.setInt(key, DateTime.now().millisecondsSinceEpoch);
  } else {
    await prefs.remove(key);
    if (!prefs.containsKey(alertKey) && !prefs.containsKey(breakingKey)) {
      await prefs.remove('seenNews');
      await Workmanager().cancelByUniqueName(job);
      await notifications.cancel(id: 1);
    }
  }
  (breaking ? breakingEnabled : alertsEnabled).value = value;
}

Future<void> reminder(
    int id, String race, String session, DateTime start) async {
  if (!await permission()) throw Exception('Notifications disabled');
  await notifications.zonedSchedule(
      id: id,
      title: race,
      body: session + ' starts in 15 minutes',
      scheduledDate: tz.TZDateTime.from(
          start.subtract(const Duration(minutes: 15)), tz.UTC),
      notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
              'sessions', 'Race weekend reminders',
              importance: Importance.high)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
}
