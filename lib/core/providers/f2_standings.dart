import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:html/parser.dart' as html;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/roster.dart';
import '../models/f2_season.dart';

String shortF2Name((String, String, String) d) =>
    '${d.$1[0]}. ${d.$2.replaceAll(" Jr.", "")}';
final f2Ids = {for (final e in f2Roster.entries) shortF2Name(e.value): e.key};

Map<String, int> parseF2(String page, int minimum) {
  final rows = <String, int>{};
  for (final tr in html.parse(page).querySelectorAll('table tr')) {
    final cells = tr.querySelectorAll('th,td');
    if (cells.isEmpty) continue;
    final parts = cells.first.children;
    if (parts.length < 2) continue;
    final rank = int.tryParse(parts.first.text.trim());
    if (rank == null) continue;
    final name = parts.last.text.trim();
    final points = int.tryParse(cells.last.text.trim());
    if (rank != rows.length + 1 ||
        name.isEmpty ||
        rows.containsKey(name) ||
        points == null ||
        points < 0) throw const FormatException();
    rows[name] = points;
  }
  if (rows.length < minimum) throw const FormatException();
  return rows;
}

class F2Standings extends ChangeNotifier with WidgetsBindingObserver {
  static const key = 'f2.standings.2026';
  Map<String, int> driversF2 = initialDrivers, teamsF2 = initialTeams;
  DateTime? checked;
  bool updating = false, offline = false, _closed = false;
  Timer? _timer;
  final _http = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15)));
  (int, int)? resultF2(String? id) {
    final d = f2Roster[id];
    if (d == null) return null;
    final name = shortF2Name(d);
    final points = driversF2[name];
    return points == null
        ? f2Results[id]
        : (driversF2.keys.toList().indexOf(name) + 1, points);
  }

  void startF2() {
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed)
        refreshF2();
    });
    refreshF2();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        (checked == null || DateTime.now().difference(checked!).inMinutes >= 1))
      refreshF2();
  }

  Future<void> refreshF2() async {
    if (updating || _closed) return;
    updating = true;
    notifyListeners();
    try {
      if (checked == null) {
        try {
          final raw = (await SharedPreferences.getInstance()).getString(key);
          if (raw != null && !_closed) {
            final data = jsonDecode(raw);
            final d = Map<String, int>.from(data['drivers']),
                t = Map<String, int>.from(data['teams']);
            final date = DateTime.parse(data['checked']);
            if (d.length >= initialDrivers.length &&
                t.length >= initialTeams.length) {
              driversF2 = d;
              teamsF2 = t;
              checked = date;
              notifyListeners();
            }
          }
        } catch (_) {}
      }
      if (_closed) return;
      final tables = await Future.wait([
        for (final type in ['drivers', 'teams'])
          _http.get<String>(
              'https://www.fiaformula2.com/en/standings/2026/$type',
              options: Options(responseType: ResponseType.plain))
      ]);
      final d = parseF2(tables.first.data!, driversF2.length),
          t = parseF2(tables.last.data!, teamsF2.length);
      if (_closed) return;
      driversF2 = d;
      teamsF2 = t;
      checked = DateTime.now();
      offline = false;
      try {
        await (await SharedPreferences.getInstance()).setString(
            key,
            jsonEncode({
              'checked': checked!.toIso8601String(),
              'drivers': d,
              'teams': t
            }));
      } catch (_) {}
    } catch (_) {
      offline = true;
    } finally {
      updating = false;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    if (_timer != null) WidgetsBinding.instance.removeObserver(this);
    _http.close(force: true);
    super.dispose();
  }
}
