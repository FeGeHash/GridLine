import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../models/driver.dart';
import '../models/constructor.dart';
import '../models/race.dart';
import '../models/standing.dart';

class JolpicaApi {
  static const String baseUrl = 'https://api.jolpi.ca/ergast/f1/';
  final Dio _dio;

  JolpicaApi()
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'User-Agent': 'GridLine/1.0.0 Flutter',
            },
          ),
        );

  // Keep the most recent non-empty response per season and endpoint.
  Future<Map> _get(String path, {Map<String, dynamic>? queryParameters}) async {
    final key = 'gridline.api.${DateTime.now().year}.$path';
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      final data = response.data as Map;
      final mr = data['MRData'] as Map;
      if (int.tryParse('${mr['total']}') == 0) throw const FormatException();
      try {
        await (await SharedPreferences.getInstance())
            .setString(key, jsonEncode(data));
      } catch (_) {}
      return data;
    } catch (_) {
      final saved = (await SharedPreferences.getInstance()).getString(key);
      if (saved != null) return jsonDecode(saved) as Map;
      rethrow;
    }
  }

  Future<List<Race>> getSeasonSchedule({String season = 'current'}) async {
    try {
      final response = await _get('$season.json');
      final races = response['MRData']['RaceTable']['Races'] as List;
      return races.map((e) => Race.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Driver>> getDrivers({String season = 'current'}) async {
    try {
      final response = await _dio
          .get('$season/drivers.json', queryParameters: {'limit': 100});
      final drivers = response.data['MRData']['DriverTable']['Drivers'] as List;
      return drivers.map((e) => Driver.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Constructor>> getConstructors({String season = 'current'}) async {
    try {
      final response = await _dio
          .get('$season/constructors.json', queryParameters: {'limit': 100});
      final constructors =
          response.data['MRData']['ConstructorTable']['Constructors'] as List;
      return constructors.map((e) => Constructor.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<DriverStanding>> getDriverStandings(
      {String season = 'current'}) async {
    try {
      final response = await _get('$season/driverstandings.json',
          queryParameters: {'limit': 100});
      final standingsList =
          response['MRData']['StandingsTable']['StandingsLists'] as List;
      if (standingsList.isEmpty) return [];
      final standings = standingsList.first['DriverStandings'] as List;
      return standings.map((e) => DriverStanding.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ConstructorStanding>> getConstructorStandings(
      {String season = 'current'}) async {
    try {
      final response = await _get('$season/constructorstandings.json',
          queryParameters: {'limit': 100});
      final standingsList =
          response['MRData']['StandingsTable']['StandingsLists'] as List;
      if (standingsList.isEmpty) return [];
      final standings = standingsList.first['ConstructorStandings'] as List;
      return standings.map((e) => ConstructorStanding.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getDriverSeasonResults({
    required String driverId,
    String season = 'current',
  }) async {
    try {
      final response = await _dio.get(
        '$season/drivers/$driverId/results.json',
        queryParameters: {'limit': 100},
      );
      final races = response.data['MRData']['RaceTable']['Races'] as List;
      return races.map((race) {
        final result = (race['Results'] as List?)?.firstOrNull;
        return {
          'raceName': race['raceName'],
          'circuit': race['Circuit'],
          'date': race['date'],
          'round': race['round'],
          'position': result?['positionText'] ?? result?['position'],
          'grid': result?['grid'],
          'points': result?['points'],
          'constructor': result?['Constructor'],
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> classification(
      Race race, String event) async {
    final response = await _get('${race.season}/${race.round}/$event.json',
        queryParameters: {'limit': 100});
    final races = response['MRData']['RaceTable']['Races'] as List;
    final key = {
      'results': 'Results',
      'qualifying': 'QualifyingResults',
      'sprint': 'SprintResults'
    }[event]!;
    return races.isEmpty
        ? []
        : List<Map<String, dynamic>>.from(races.first[key] ?? []);
  }
}
