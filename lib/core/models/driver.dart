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
  });

  String get fullName => '$givenName $familyName';
  String get shortName => code ?? familyName.substring(0, 3).toUpperCase();
  String get displayNumber => permanentNumber ?? '?';
  String get teamName => constructorName ?? '';

  factory Driver.fromJson(Map<String, dynamic> json) {
    final constructors = json['Constructors'] as List?;
    return Driver(
      driverId: json['driverId'] ?? '',
      permanentNumber: json['permanentNumber'],
      code: json['code'],
      givenName: json['givenName'] ?? '',
      familyName: json['familyName'] ?? '',
      dateOfBirth: json['dateOfBirth'],
      nationality: json['nationality'],
      constructorId: (constructors != null && constructors.isNotEmpty)
          ? constructors[0]['constructorId']
          : null,
      constructorName: (constructors != null && constructors.isNotEmpty)
          ? constructors[0]['name']
          : null,
    );
  }
}
