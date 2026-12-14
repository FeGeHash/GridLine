import 'dart:convert';
import 'package:flutter/services.dart';

const recordIndex =
    'https://en.wikipedia.org/wiki/List_of_Formula_One_driver_records';
String recordSearchKey(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll('ü', 'u')
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('á', 'a')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ã', 'a')
    .replaceAll('ç', 'c')
    .replaceAll('ñ', 'n');

class DriverRecord {
  DriverRecord.fromJson(Map<String, dynamic> row)
      : title = row['title'],
        category = row['category'],
        value = row['value'],
        detail = row['detail'],
        group = row['group'],
        year = row['year'],
        drivers = List<String>.from(row['drivers']),
        source = row['url'] ?? '$recordIndex#${row["anchor"]}';

  final String title, category, value, detail, source;
  final int? year;
  final bool group;
  final List<String> drivers;
  late final String search = recordSearchKey([
    title,
    category,
    detail,
    value,
    ...drivers,
    if (year != null) year.toString()
  ].join(' '));

  bool includes(String id) => drivers.any((name) => driverId(name) == id);
  // Use full identifiers for ambiguous surnames and the app's active roster.
  static String driverId(String name) => switch (name) {
        'Max Verstappen' => 'max_verstappen',
        'Carlos Sainz Jr.' => 'sainz',
        'Michael Schumacher' => 'michael_schumacher',
        'Ralf Schumacher' => 'ralf_schumacher',
        'Nico Rosberg' => 'rosberg',
        'Keke Rosberg' => 'keke_rosberg',
        _ => recordSearchKey(name.split(' ').last),
      };
  static Future<List<DriverRecord>> load() async {
    final raw = await rootBundle.loadString('assets/driver_records.json');
    return [
      for (final row in jsonDecode(raw) as List) DriverRecord.fromJson(row)
    ];
  }
}
