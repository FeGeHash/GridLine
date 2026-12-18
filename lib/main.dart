import 'dart:async';
import 'screens/free_tour.dart';
import 'screens/news_screen.dart';

import 'core/services/alerts.dart';
import 'widgets/launcher_publisher.dart';
import 'core/services/home_widget.dart';
import 'screens/widget_studio.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_data.dart';

import 'core/providers/theme_provider.dart';
import 'core/providers/favorites_provider.dart';
import 'core/providers/drivers_provider.dart';
import 'core/providers/standings_provider.dart';
import 'core/providers/races_provider.dart';
import 'core/providers/news_provider.dart';
import 'core/providers/pro_provider.dart';
import 'screens/grid_home.dart';
import 'screens/widgets_screen.dart';
import 'screens/calendar_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GridLineApp());
}

class GridLineApp extends StatelessWidget {
  const GridLineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LayoutStore()..load()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => DriversProvider()),
        ChangeNotifierProvider(
            create: (_) => StandingsProvider()
              ..startF2()
              ..refreshCareer()),
        ChangeNotifierProvider(create: (_) => RacesProvider()..loadRaces()),
        ChangeNotifierProvider(create: (_) {
          final p = ProProvider();
          p.initialize();
          return p;
        }),
        ChangeNotifierProxyProvider<ProProvider, NewsProvider>(
          create: (_) => NewsProvider()
            ..loadNews()
            ..loadBookmarks(),
          update: (_, pro, news) => news!
            ..updateFilterAccess(pro.isFeatureAvailable(ProFeature.newsPro)),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          final favorite = context
              .select<FavoritesProvider, String?>((p) => p.favoriteDriverId);
          final constructor = context.select<StandingsProvider, String?>((p) =>
              p.driverStandings
                  .where((s) => s.driverId == favorite)
                  .firstOrNull
                  ?.constructorId);
          final fallback = context.select<DriversProvider, String?>(
              (p) => p.getDriverById(favorite ?? '')?.constructorId);
          final team = context.select<FavoritesProvider, String?>(
              (p) => p.favoriteConstructorId);
          final accent =
              themeProvider.accentFor(team ?? constructor ?? fallback);
          return MaterialApp(
            navigatorKey: alertNavigator,
            title: 'GRIDLINE',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeData(
                themeProvider.followTeam || themeProvider.fixedTeam != null
                    ? GridLineTheme.carbonRed
                    : themeProvider.currentTheme,
                accent: accent),
            builder: (context, child) => androidHome
                ? Stack(fit: StackFit.expand, children: [
                    Material(
                        type: MaterialType.transparency,
                        child: LauncherPublisher(
                            key: LauncherPublisher.publisher)),
                    child!
                  ])
                : child!,
            home: const MainNavigation(autoTour: true),
          );
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, this.autoTour = false});
  final bool autoTour;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  Timer? _refresh;
  DateTime lastSync = DateTime.now();
  void _sync() {
    if (!mounted ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        DateTime.now().difference(lastSync).inMinutes < 5) return;
    lastSync = DateTime.now();
    context.read<StandingsProvider>()
      ..loadStandings()
      ..refreshCareer();
    context.read<RacesProvider>().loadRaces();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  int _currentIndex = 0;
  final _visited = <int>{0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh = Timer.periodic(const Duration(minutes: 15), (_) => _sync());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DriversProvider>().loadDrivers();
      context.read<StandingsProvider>().loadStandings();
      if (widget.autoTour) FreeTour.showOnce(context);
      setupAlerts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classic = context.watch<ThemeProvider>().classic;
    final screens = <Widget>[
      GridHome(classic: classic),
      const WidgetsScreen(),
      const _Racing(),
      const NewsScreen(),
      const Explore()
    ];
    final primary = theme.colorScheme.primary;
    final selectedColor = primary.computeLuminance() < .28
        ? Color.lerp(primary, Colors.white, .24)!
        : primary;

    return Scaffold(
        body: ColoredBox(
            color: Colors.black,
            child: IndexedStack(index: _currentIndex, children: [
              for (final (i, screen) in screens.indexed)
                TickerMode(
                    enabled: i == _currentIndex,
                    child: _visited.contains(i)
                        ? screen
                        : const SizedBox.shrink()),
            ])),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Center(
                heightFactor: 1,
                child: Container(
                    constraints: const BoxConstraints(maxWidth: 560),
                    margin: const EdgeInsets.fromLTRB(12, 5, 12, 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(classic ? 14 : 25),
                        border: Border.all(
                            color: theme.colorScheme.outline, width: .7)),
                    child: Row(children: [
                      for (final (i, item) in const [
                        ('Home', Icons.home_rounded),
                        ('Widgets', Icons.grid_view),
                        ('Racing', Icons.sports_score_rounded),
                        ('News', Icons.article_outlined),
                        ('Explore', Icons.explore_outlined)
                      ].indexed)
                        Expanded(
                            child: Semantics(
                                selected: i == _currentIndex,
                                button: true,
                                child: InkWell(
                                    borderRadius: BorderRadius.circular(19),
                                    onTap: () => setState(() {
                                          _visited.add(i);
                                          _currentIndex = i;
                                        }),
                                    child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 190),
                                        height: 52,
                                        decoration: classic
                                            ? BoxDecoration(
                                                border: Border(
                                                    bottom: BorderSide(
                                                        width: 3,
                                                        color: i ==
                                                                _currentIndex
                                                            ? primary
                                                            : Colors
                                                                .transparent)))
                                            : BoxDecoration(
                                                color: i == _currentIndex
                                                    ? primary.withValues(
                                                        alpha: .15)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(19)),
                                        child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              AnimatedScale(
                                                  scale: i == _currentIndex
                                                      ? 1.1
                                                      : 1,
                                                  duration: MediaQuery
                                                          .disableAnimationsOf(
                                                              context)
                                                      ? Duration.zero
                                                      : const Duration(
                                                          milliseconds: 180),
                                                  child: Icon(item.$2,
                                                      color: i == _currentIndex
                                                          ? selectedColor
                                                          : theme.colorScheme
                                                              .onSurfaceVariant,
                                                      size: 21)),
                                              const SizedBox(height: 3),
                                              FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(item.$1,
                                                      style: TextStyle(
                                                          fontSize: classic
                                                              ? 12
                                                              : 10.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: i ==
                                                                  _currentIndex
                                                              ? selectedColor
                                                              : theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant)))
                                            ])))))
                    ])))));
  }
}

class _Racing extends StatefulWidget {
  const _Racing();
  @override
  State<_Racing> createState() => _RacingState();
}

class _RacingState extends State<_Racing> {
  bool standings = false;
  @override
  Widget build(BuildContext context) => SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: SegmentedButton<bool>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                      value: false,
                      icon: Icon(Icons.sports_score),
                      label: Text('Races')),
                  ButtonSegment(
                      value: true,
                      icon: Icon(Icons.leaderboard_outlined),
                      label: Text('Standings'))
                ],
                selected: {standings},
                onSelectionChanged: (v) =>
                    setState(() => standings = v.first))),
        Expanded(
            child: IndexedStack(
                index: standings ? 1 : 0,
                children: const [SeasonCalendar(), GridStandings()]))
      ]));
}
