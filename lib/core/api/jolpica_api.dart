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

  Future<List<Race>> getSeasonSchedule({String season = 'current'}) async {
    try {
      final response = await _dio.get('$season.json');
      final races = response.data['MRData']['RaceTable']['Races'] as List;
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
      final response = await _dio
          .get('$season/driverstandings.json', queryParameters: {'limit': 100});
      final standingsList =
          response.data['MRData']['StandingsTable']['StandingsLists'] as List;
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
      final response = await _dio.get('$season/constructorstandings.json',
          queryParameters: {'limit': 100});
      final standingsList =
          response.data['MRData']['StandingsTable']['StandingsLists'] as List;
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
    final response = await _dio.get('${race.season}/${race.round}/$event.json',
        queryParameters: {'limit': 100});
    final races = response.data['MRData']['RaceTable']['Races'] as List;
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
