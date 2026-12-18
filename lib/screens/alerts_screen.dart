import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/news_provider.dart';
import '../core/services/alerts.dart';
import 'article_viewer_screen.dart';

class DriverBell extends StatelessWidget {
  const DriverBell({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
      valueListenable: alertsEnabled,
      builder: (_, on, child) => IconButton(
          tooltip: 'Driver alerts',
          icon: Icon(
              on ? Icons.notifications_active : Icons.notifications_outlined,
              color: on ? Theme.of(context).colorScheme.primary : Colors.white),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const DriverAlerts()))));
}

class DriverAlerts extends StatefulWidget {
  const DriverAlerts({super.key, this.inTour = false});
  final bool inTour;
  @override
  State<DriverAlerts> createState() => _AlertsState();
}

class _AlertsState extends State<DriverAlerts> {
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final id = context.watch<FavoritesProvider>().favoriteDriverId;
    final news = context.watch<NewsProvider>();
    final stories = news.articles.where((a) => mentions(a, id ?? '')).toList();
    return Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: !widget.inTour,
            title: const Text('Driver alerts')),
        body: RefreshIndicator(
            onRefresh: news.loadNews,
            child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(14),
                children: [
                  ValueListenableBuilder(
                      valueListenable: alertsEnabled,
                      builder: (_, on, child) => SwitchListTile(
                          title: Text(id == null
                              ? 'Choose a driver in Settings'
                              : driverLabel(id)),
                          subtitle: Text(!supportsAlerts
                              ? 'Background alerts require Android.'
                              : 'Check for new mentions about every 30 minutes. Android may delay delivery. Tap an alert to read the latest story.'),
                          value: on,
                          onChanged: busy ||
                                  !supportsAlerts ||
                                  (!on && id == null)
                              ? null
                              : (v) async {
                                  setState(() => busy = true);
                                  try {
                                    await toggleAlerts(v);
                                  } catch (_) {
                                    if (context.mounted)
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Could not update alerts. Check Android notification permissions.')));
                                  } finally {
                                    if (mounted) setState(() => busy = false);
                                  }
                                })),
                  ValueListenableBuilder(
                      valueListenable: breakingEnabled,
                      builder: (_, on, child) => SwitchListTile(
                          title: const Text('Breaking news'),
                          subtitle: const Text(
                              'Check headlines for announcements, penalties and schedule changes about every 30 minutes.'),
                          value: on,
                          onChanged: busy || !supportsAlerts
                              ? null
                              : (v) async {
                                  setState(() => busy = true);
                                  try {
                                    await toggleAlerts(v, breaking: true);
                                  } catch (_) {
                                    if (context.mounted)
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Check Android notification permissions.')));
                                  } finally {
                                    if (mounted) setState(() => busy = false);
                                  }
                                })),
                  const Divider(),
                  const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('RECENT MENTIONS')),
                  if (news.isLoading) const LinearProgressIndicator(),
                  if (stories.isEmpty && !news.isLoading)
                    Text(news.error ??
                        'No matching stories in the latest feed.'),
                  for (final a in stories)
                    Card(
                        child: ListTile(
                            title: Text(a.title),
                            subtitle: Text(a.source),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ArticleViewerScreen(url: a.url)))))
                ])));
  }
}
