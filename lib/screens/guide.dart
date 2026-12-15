import 'package:flutter/material.dart';

enum Guide {
  faq('FAQ', Icons.help_outline),
  privacy('Privacy policy', Icons.privacy_tip_outlined);

  const Guide(this.title, this.icon);
  final String title;
  final IconData icon;
}

const policy = [
  (
    'GridLine beta  •  15 December 2026',
    'You can use GridLine without an account. This beta has no built-in advertising or analytics service.'
  ),
  (
    'On your device',
    'Google Play handles purchases and checks Pro ownership. GridLine stores quiz answers, points, free Pro passes, predictions, saved races, favorites, appearance, bookmarked links and widget layouts locally. The app also saves widget images that your launcher can display to anyone who can see your home screen.'
  ),
  (
    'When you open GridLine',
    'The app requests racing data from Jolpica F1 and news feeds from BBC Sport, Sky Sports, Motorsport.com, Autosport and PlanetF1. If you enable the bell on Main, Android periodically checks these feeds in the background. Matching happens on your device. GridLine saves recent matching links locally to avoid duplicate alerts. Headlines can appear on your lock screen. Turn alerts off with the bell. These services and image hosts receive your IP address, requested address and request headers.'
  ),
  (
    'Reading an article',
    'The in-app reader loads the publisher’s website with JavaScript enabled. The site and its partners may use cookies, local storage, advertising and analytics. Their privacy policies apply. Use the site’s consent controls where available.'
  ),
  (
    'Storage and deletion',
    'Remove a bookmark by tapping it again or change favorites in Settings. Local preferences remain until changed or cleared. To reset the app and its reader data, use Android Settings → Apps → GridLine → Storage → Clear data. This also resets your saved layouts. Device backups may restore preferences. Clearing local data does not delete records held by publishers.'
  ),
  (
    'Questions',
    'For general privacy questions, open an issue at github.com/FeGeHash/GridLine. Do not post personal details in an issue.'
  )
];
const faq = [
  (
    'How do I earn free Pro?',
    'Open Daily quiz on Main. Answer five questions each day for up to 50 points. Save predictions before qualifying, then score the saved entry in Pit Wall after results are available. Each round pays once, up to 120 points. Exchange 1,000 points for one calendar month of Pro. Points and passes are stored on this device. Google Play restore applies only to purchases.'
  ),
  (
    'How do I save a race?',
    'On Main, open Calendar. Tap the bookmark beside a round, then choose Saved. Tap Local to switch the calendar to UTC. The widgets show local times.'
  ),
  (
    'How does Head to head work?',
    'Pick two drivers from the standings. Only Grands Prix both entered count. Last five uses their five most recent shared rounds. Sprint points are excluded.'
  ),
  (
    'How do I restore Pro?',
    'Use the same Google Play account. Open Settings → Upgrade or Manage → Restore purchases.'
  ),
  (
    'Where is my driver in the standings?',
    'If your favorite is outside the top five, the standings widget adds their ranked row below the leaders. Drivers without a championship result may have no points listed.'
  ),
  (
    'Why hasn’t my widget changed?',
    'Open GridLine to refresh the widget images. For custom layouts, tap Save and check that the widget on your phone matches the slot you edited.'
  ),
  (
    'What does Pro add?',
    'Everyone gets the full news feed and race calendar. Pro adds driver comparisons, historical seasons, session results, reminders, news filters and Widget Studio.'
  ),
  (
    'Can I read bookmarks offline?',
    'Bookmarks save links, not copies. The saved view shows matching stories still in the feed. A connection is required to read them.'
  ),
  (
    'Why does a story ask for cookies or a subscription?',
    'You are reading the original website inside GridLine. The publisher controls access. Tap × to return to News or pull down on the feed to refresh.'
  )
];

class GuideScreen extends StatelessWidget {
  const GuideScreen(this.guide, {super.key});
  final Guide guide;
  @override
  Widget build(BuildContext context) {
    final questions = guide == Guide.faq;
    final items = questions ? faq : policy;
    return Scaffold(
        appBar: AppBar(title: FittedBox(child: Text(guide.title))),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: ListView(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 36),
                        children: [
                          for (final item in items)
                            if (questions)
                              ExpansionTile(
                                  title: Text(item.$1),
                                  expandedAlignment: Alignment.centerLeft,
                                  childrenPadding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 20),
                                  children: [
                                    Text(item.$2,
                                        style: const TextStyle(height: 1.55))
                                  ])
                            else
                              Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SelectableText(item.$1,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18)),
                                        const SizedBox(height: 8),
                                        SelectableText(item.$2,
                                            style:
                                                const TextStyle(height: 1.55))
                                      ]))
                        ])))));
  }
}
