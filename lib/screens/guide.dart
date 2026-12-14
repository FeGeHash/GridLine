import 'package:flutter/material.dart';

enum Guide {
  tour('How to use GridLine', Icons.play_circle_outline),
  faq('FAQ', Icons.help_outline),
  privacy('Privacy policy', Icons.privacy_tip_outlined);

  const Guide(this.title, this.icon);
  final String title;
  final IconData icon;
}

const policy = [
  (
    'GridLine beta  •  13 December 2026',
    'You can use GridLine without an account. This beta has no built-in advertising or analytics service.'
  ),
  (
    'On your device',
    'Google Play handles purchases and checks Pro ownership. GridLine stores predictions, saved races, favorites, appearance, bookmarked links and widget layouts locally. The app also saves widget images that your launcher can display to anyone who can see your home screen.'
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
const steps = [
  (
    'Pick your driver',
    'Open Settings → Favorite Driver. Choose Current, Reserve or Test, then tap a name. Return to Main to see your driver’s colors.',
    Icons.star_rounded,
    '16   LECLERC'
  ),
  (
    'Add a home widget',
    'Touch and hold an empty spot on your Android home screen. Select Widgets → GridLine and drag a card onto the screen. Repeat for more cards.',
    Icons.widgets_outlined,
    '+   STANDINGS'
  ),
  (
    'Explore driver records',
    'Tap Records on Main. Choose My favorite for your driver or All drivers to search the field. History shows dated milestones, including records that changed hands.',
    Icons.emoji_events_outlined,
    'RECORDS'
  ),
  (
    'Try Pit Wall',
    'On Main, open Pit Wall to compare strategies, simulate a round and score predictions. Pro adds Driver DNA and rivalry stats.',
    Icons.speed,
    'PIT WALL'
  ),
  (
    'Design a layout',
    'In Widgets → Widget Studio (Pro), choose a slot and add a stat. Drag it into place, tap to edit and press Save. Add the matching slot to your home screen.',
    Icons.touch_app_outlined,
    'P2   •   POINTS'
  ),
  (
    'Read and save',
    'Tap a headline in News. Use × to return to the feed. Tap the bookmark on a card, then the bookmark count at the top to find it again.',
    Icons.bookmark_rounded,
    'SAVED   01'
  )
];

class GuideScreen extends StatefulWidget {
  const GuideScreen(this.guide, {super.key});
  final Guide guide;
  @override
  State<GuideScreen> createState() => _GuideState();
}

class _GuideState extends State<GuideScreen> {
  final pages = PageController();
  int index = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final tour = widget.guide == Guide.tour;
    final questions = widget.guide == Guide.faq;
    final items = questions ? faq : policy;
    return Scaffold(
        appBar: AppBar(title: FittedBox(child: Text(widget.guide.title))),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: !tour
                        ? ListView(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 36),
                            children: [
                                for (final item in items)
                                  if (questions)
                                    ExpansionTile(
                                        title: Text(item.$1),
                                        expandedAlignment: Alignment.centerLeft,
                                        childrenPadding:
                                            const EdgeInsets.fromLTRB(
                                                16, 0, 16, 20),
                                        children: [
                                          Text(item.$2,
                                              style:
                                                  const TextStyle(height: 1.55))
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
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 18)),
                                              const SizedBox(height: 8),
                                              SelectableText(item.$2,
                                                  style: const TextStyle(
                                                      height: 1.55))
                                            ]))
                              ])
                        : Column(children: [
                            Expanded(
                                child: PageView.builder(
                                    controller: pages,
                                    onPageChanged: (v) =>
                                        setState(() => index = v),
                                    itemCount: steps.length,
                                    itemBuilder: (context, i) {
                                      final step = steps[i];
                                      return ListView(
                                          padding: const EdgeInsets.all(24),
                                          children: [
                                            Container(
                                                height: 190,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            26),
                                                    border: Border.all(
                                                        color: accent.withValues(
                                                            alpha: .7)),
                                                    gradient: LinearGradient(
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                        colors: [
                                                          accent.withValues(
                                                              alpha: .35),
                                                          Colors.black
                                                        ])),
                                                child: TweenAnimationBuilder<
                                                        double>(
                                                    key: ValueKey(index == i),
                                                    tween: Tween(
                                                        begin:
                                                            reduced ? 1.0 : 0.0,
                                                        end: 1.0),
                                                    duration: const Duration(
                                                        milliseconds: 850),
                                                    curve: Curves.easeOutCubic,
                                                    builder: (_, v, child) => Transform.translate(offset: Offset(i == 2 ? 70 * (1 - v) : 0, 30 * (1 - v)), child: Opacity(opacity: v, child: child)),
                                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                                                      Icon(step.$3,
                                                          size: 68,
                                                          color: accent),
                                                      const SizedBox(
                                                          height: 16),
                                                      FittedBox(
                                                          child: Text(step.$4,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  fontStyle:
                                                                      FontStyle
                                                                          .italic,
                                                                  letterSpacing:
                                                                      2)))
                                                    ]))),
                                            const SizedBox(height: 32),
                                            Text(step.$1,
                                                style: const TextStyle(
                                                    fontSize: 26,
                                                    fontWeight:
                                                        FontWeight.w800)),
                                            const SizedBox(height: 12),
                                            Text(step.$2,
                                                style: const TextStyle(
                                                    height: 1.6, fontSize: 17))
                                          ]);
                                    })),
                            Padding(
                                padding: const EdgeInsets.all(20),
                                child: Row(children: [
                                  for (int n = 0; n < steps.length; n++)
                                    AnimatedContainer(
                                        duration: Duration(
                                            milliseconds: reduced ? 0 : 220),
                                        margin: const EdgeInsets.only(right: 5),
                                        width: index == n ? 26 : 8,
                                        height: 7,
                                        decoration: BoxDecoration(
                                            color: index == n
                                                ? accent
                                                : Colors.white24,
                                            borderRadius:
                                                BorderRadius.circular(5))),
                                  const Spacer(),
                                  FilledButton(
                                      onPressed: () {
                                        if (index == steps.length - 1) {
                                          Navigator.pop(context);
                                        } else if (reduced) {
                                          pages.jumpToPage(index + 1);
                                        } else {
                                          pages.nextPage(
                                              duration: const Duration(
                                                  milliseconds: 320),
                                              curve: Curves.easeOut);
                                        }
                                      },
                                      child: Text(index == steps.length - 1
                                          ? 'Done'
                                          : 'Next'))
                                ]))
                          ])))));
  }
}
