class Driver {
  final String driverId;
  final String? permanentNumber;
  final String? code;
  final String givenName;
  final String familyName;
  final String? dateOfBirth;
  final String? nationality;
  final String? constructorId;
  final String? constructorName;
  final int? position;
  final double? points;

  Driver({
    required this.driverId,
    this.permanentNumber,
    this.code,
    required this.givenName,
    required this.familyName,
    this.dateOfBirth,
    this.nationality,
    this.constructorId,
    this.constructorName,
    this.position,
    this.points,
  });

  String get fullName => '$givenName $familyName';
  String get shortName => code ?? familyName.substring(0, 3).toUpperCase();
  String get displayNumber => permanentNumber ?? '?';

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      driverId: json['driverId'] ?? '',
      permanentNumber: json['permanentNumber'],
      code: json['code'],
      givenName: json['givenName'] ?? '',
      familyName: json['familyName'] ?? '',
      dateOfBirth: json['dateOfBirth'],
      nationality: json['nationality'],
    );
  }
}
