class DriverStanding {
  final int position;
  final String driverId;
  final String driverName;
  final String? driverCode;
  final String? driverNumber;
  final String? constructorId;
  final String constructorName;
  final double points;
  final int wins;

  DriverStanding({
    required this.position,
    required this.driverId,
    required this.driverName,
    this.driverCode,
    this.driverNumber,
    this.constructorId,
    required this.constructorName,
    required this.points,
    required this.wins,
  });

  /// Alias for constructorName for UI consistency
  String get teamName => constructorName;

  factory DriverStanding.fromJson(Map<String, dynamic> json) {
    final driver = json['Driver'] ?? {};
    final constructors = json['Constructors'] ?? [];
    return DriverStanding(
      position: int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      driverId: driver['driverId'] ?? '',
      driverName:
          '${driver['givenName'] ?? ''} ${driver['familyName'] ?? ''}'.trim(),
      driverCode: driver['code'],
      driverNumber: driver['permanentNumber'],
      constructorId:
          (constructors.isNotEmpty) ? constructors[0]['constructorId'] : null,
      constructorName:
          (constructors.isNotEmpty) ? constructors[0]['name'] : 'Unknown',
      points: double.tryParse(json['points']?.toString() ?? '0') ?? 0,
      wins: int.tryParse(json['wins']?.toString() ?? '0') ?? 0,
    );
  }
}

class ConstructorStanding {
  final int position;
  final String constructorId;
  final String constructorName;
  final String? nationality;
  final double points;
  final int wins;

  ConstructorStanding({
    required this.position,
    required this.constructorId,
    required this.constructorName,
    this.nationality,
    required this.points,
    required this.wins,
  });

  factory ConstructorStanding.fromJson(Map<String, dynamic> json) {
    final constructor = json['Constructor'] ?? {};
    return ConstructorStanding(
      position: int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      constructorId: constructor['constructorId'] ?? '',
      constructorName: constructor['name'] ?? '',
      nationality: constructor['nationality'],
      points: double.tryParse(json['points']?.toString() ?? '0') ?? 0,
      wins: int.tryParse(json['wins']?.toString() ?? '0') ?? 0,
    );
  }
}

String ordinalPosition(int n) {
  final suffix = n % 100 >= 11 && n % 100 <= 13
      ? 'th'
      : const {1: 'st', 2: 'nd', 3: 'rd'}[n % 10] ?? 'th';
  return '$n$suffix';
}

String formatStandingPoints(double points) =>
    points == points.truncateToDouble()
        ? points.toInt().toString()
        : points.toString();
