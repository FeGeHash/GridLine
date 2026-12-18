import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/races_provider.dart';
import '../theme/app_theme.dart';
import '../theme/theme_data.dart';
import '../../widgets/launcher_cards.dart';

const widgetJob = 'gridline.weekend.refresh';
Future<void> refreshWeekend() async {
  if (ui.PlatformDispatcher.instance.implicitView == null) return;
  final installed = (await HomeWidget.getInstalledWidgets())
      .map((e) => e.androidClassName?.split('.').last)
      .toSet();
  final keys = {'RaceWidget': 'race', 'SessionsWidget': 'sessions'}
    ..removeWhere((k, v) => !installed.contains(k));
  if (keys.isEmpty) return;
  final base = await getApplicationSupportDirectory();
  final races = RacesProvider();
  try {
    final prefs = await SharedPreferences.getInstance();
    final accent = prefs.getInt('widgetAccent');
    final theme = AppTheme.getThemeData(GridLineTheme.carbonRed,
        accent: accent == null ? null : Color(accent));
    final started = DateTime.now();
    await races.loadRaces();
    if (races.upcomingRaces.isEmpty) return;
    for (final entry in keys.entries) {
      final key = entry.value;
      final target = File('${base.path}/widget-$key.png');
      if (!await target.exists()) continue;
      final size = Size(400, key == 'race' ? 192 : 254);
      final path = await HomeWidget.renderFlutterWidget(
          MediaQuery(
              data: MediaQueryData(size: size),
              child: Theme(
                  data: theme,
                  child: Material(
                      type: MaterialType.transparency,
                      child: ChangeNotifierProvider.value(
                          value: races,
                          child: SizedBox(
                              width: size.width,
                              child: launcherPresets[key]))))),
          key: 'weekend_$key',
          logicalSize: size,
          pixelRatio: 1.55);
      if (!await target.exists() ||
          !(await target.lastModified()).isBefore(started)) continue;
      await File(path).rename(target.path);
      await HomeWidget.updateWidget(
          qualifiedAndroidName: 'com.gridline.app.${entry.key}');
    }
  } finally {
    races.dispose();
  }
}
