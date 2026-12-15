import 'screens/free_tour.dart';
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
import 'screens/widgets_screen.dart';
import 'screens/news_screen.dart';
import 'screens/settings_screen.dart';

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
        ChangeNotifierProvider(create: (_) => StandingsProvider()),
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

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final _visited = <int>{0};

  final List<Widget> _screens = const [
    WidgetsScreen(main: true),
    WidgetsScreen(),
    NewsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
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
    final selectedColor = theme.colorScheme.primary;

    return Scaffold(
      body: Stack(
        children: [
          ColoredBox(
              color: Colors.black,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _currentIndex.toDouble()),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: RepaintBoundary(
                    child: IndexedStack(index: _currentIndex, children: [
                  for (final (i, screen) in _screens.indexed)
                    TickerMode(
                        enabled: i == _currentIndex,
                        child: _visited.contains(i)
                            ? screen
                            : const SizedBox.shrink()),
                ])),
                builder: (_, value, child) => Transform.translate(
                    offset: Offset((_currentIndex - value) * 7, 0),
                    child: child),
              )),
          // Custom bottom navigation
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 528),
                    child: _CustomBottomNav(
                      currentIndex: _currentIndex,
                      onTap: (index) {
                        if (index == _currentIndex) return;
                        setState(() {
                          _visited.add(index);
                          _currentIndex = index;
                        });
                      },
                      selectedColor: selectedColor,
                    ))),
          ),
        ],
      ),
    );
  }
}

class _CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color selectedColor;

  const _CustomBottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xff09090b),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _NavItem(
              label: 'Main',
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              isSelected: currentIndex == 0,
              onTap: () => onTap(0),
              selectedColor: selectedColor),
          _NavItem(
            label: 'Widgets',
            icon: Icons.grid_view,
            activeIcon: Icons.grid_view_rounded,
            isSelected: currentIndex == 1,
            onTap: () => onTap(1),
            selectedColor: selectedColor,
          ),
          _NavItem(
            label: 'News',
            icon: Icons.article_outlined,
            activeIcon: Icons.article_rounded,
            isSelected: currentIndex == 2,
            onTap: () => onTap(2),
            selectedColor: selectedColor,
          ),
          _NavItem(
            label: 'Settings',
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings_rounded,
            isSelected: currentIndex == 3,
            onTap: () => onTap(3),
            selectedColor: selectedColor,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: isSelected
                ? Border.all(color: selectedColor.withValues(alpha: .85))
                : null,
            color: isSelected
                ? Colors.black.withValues(alpha: .94)
                : Colors.transparent,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: selectedColor.withValues(alpha: 0.62),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? selectedColor
                    : Colors.white.withValues(alpha: 0.5),
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? selectedColor
                      : Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
