import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/career_totals.dart';

Map<String, List<int>> parseCareer((List<int>, String) input) {
  if ('sha256:${sha256.convert(input.$1)}' != input.$2)
    throw FormatException('Archive checksum');
  final file = ZipDecoder().decodeBytes(input.$1).findFile('f1db-drivers.csv')!;
  if (file.size > 10000000) throw FormatException('Driver table size');
  final rows = csv.decode(utf8.decode(file.content));
  final cols = [
    'totalRaceWins',
    'totalPolePositions',
    'totalPodiums',
    'totalRaceStarts'
  ].map(rows.first.indexOf).toList();
  final result = <String, List<int>>{};
  for (final row in rows.skip(1)) {
    final id = careerIds[row[rows.first.indexOf('id')]];
    if (id != null)
      result[id] = [for (final c in cols) int.parse(row[c].toString())];
  }
  if (result.length != careerIds.length)
    throw FormatException('Incomplete roster');
  return result;
}

class CareerSync {
  var totals = careerTotals;
  var tag = 'v2026.23.0';
  bool busy = false;
  void apply(dynamic data) {
    final map = <String, CareerTotals>{};
    for (final id in careerIds.values) {
      final a = data['rows'][id];
      map[id] = (wins: a[0], poles: a[1], podiums: a[2], starts: a[3]);
    }
    tag = data['tag'];
    totals = {...careerTotals, ...map};
  }

  Future<void> refresh(VoidCallback changed) async {
    if (busy) return;
    busy = true;
    final dio = Dio(BaseOptions(
        connectTimeout: Duration(seconds: 10),
        receiveTimeout: Duration(seconds: 30)));
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('career.table');
      if (cached != null && identical(totals, careerTotals)) {
        try {
          apply(jsonDecode(cached));
          changed();
        } catch (_) {
          await prefs.remove('career.table');
        }
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - (prefs.getInt('career.checked') ?? 0) < 86400000) return;
      final meta = (await dio
              .get('https://api.github.com/repos/f1db/f1db/releases/latest'))
          .data;
      final next = meta['tag_name'] as String;
      if (!RegExp(r'^v\d{4}\.\d{1,3}\.\d{1,3}$').hasMatch(next)) return;
      int version(String v) => v
          .substring(1)
          .split('.')
          .fold<int>(0, (n, s) => n * 1000 + int.parse(s));
      if (version(next) > version(tag)) {
        final asset = (meta['assets'] as List)
            .firstWhere((a) => a['name'] == 'f1db-csv.zip');
        if (asset['size'] > 12000000) return;
        final bytes = (await dio.get<List<int>>(
                'https://github.com/f1db/f1db/releases/download/$next/f1db-csv.zip',
                options: Options(responseType: ResponseType.bytes),
                onReceiveProgress: (n, _) {
          if (n > 12000000) throw FormatException();
        }))
            .data!;
        final rows =
            await compute(parseCareer, (bytes, asset['digest'] as String));
        final data = {'tag': next, 'rows': rows};
        apply(data);
        changed();
        await prefs.setString('career.table', jsonEncode(data));
      }
      await prefs.setInt('career.checked', now);
    } catch (_) {/* Keep the last complete table while offline. */} finally {
      dio.close();
      busy = false;
    }
  }
}
