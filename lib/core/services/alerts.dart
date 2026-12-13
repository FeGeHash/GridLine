import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';
import '../api/news_service.dart';
import '../models/news_article.dart';
import '../../screens/article_viewer_screen.dart';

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
  final name = normalize(id.split('_').last);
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
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('favoriteDriverId');
    final since = prefs.getInt(alertKey);
    if (id == null || since == null) return true;
    final feed = await NewsService().fetchNews();
    await prefs.reload();
    if (prefs.getInt(alertKey) != since ||
        prefs.getString('favoriteDriverId') != id) return true;
    final seen = (prefs.getStringList('seenNews') ?? []).toSet();
    final fresh = newStories(feed, id, since, seen);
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
                'driver_news', 'Favorite driver news',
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
  final prefs = await SharedPreferences.getInstance();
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
Future<void> toggleAlerts(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  if (value) {
    if (!await permission()) throw Exception('Notifications disabled');
    await Workmanager().registerPeriodicTask(job, job,
        frequency: const Duration(minutes: 30),
        constraints: Constraints(networkType: NetworkType.connected));
    await prefs.setInt(alertKey, DateTime.now().millisecondsSinceEpoch);
  } else {
    await prefs.remove(alertKey);
    await prefs.remove('seenNews');
    await Workmanager().cancelByUniqueName(job);
    await notifications.cancel(id: 1);
  }
  alertsEnabled.value = value;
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
