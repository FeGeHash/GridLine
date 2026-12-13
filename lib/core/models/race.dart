class Race {
  final String season;
  final int round;
  final String raceName;
  final Circuit circuit;
  final String date;
  final String? time;
  final List<Session> sessions;

  Race({
    required this.season,
    required this.round,
    required this.raceName,
    required this.circuit,
    required this.date,
    this.time,
    this.sessions = const [],
  });

  String? get startDateTimeIso => time != null ? '${date}T${time}Z' : '${date}T00:00:00Z';

  factory Race.fromJson(Map<String, dynamic> json) {
    return Race(
      season: json['season'] ?? '',
      round: int.tryParse(json['round']?.toString() ?? '0') ?? 0,
      raceName: json['raceName'] ?? '',
      circuit: Circuit.fromJson(json['Circuit'] ?? {}),
      date: json['date'] ?? '',
      time: json['time'],
    );
  }
}

class Circuit {
  final String circuitId;
  final String circuitName;
  final String? locality;
  final String? country;
  final double? lat;
  final double? lng;

  Circuit({
    required this.circuitId,
    required this.circuitName,
    this.locality,
    this.country,
    this.lat,
    this.lng,
  });

  String get location => [locality, country].where((e) => e != null).join(', ');

  factory Circuit.fromJson(Map<String, dynamic> json) {
    return Circuit(
      circuitId: json['circuitId'] ?? '',
      circuitName: json['circuitName'] ?? '',
      locality: json['Location']?['locality'],
      country: json['Location']?['country'],
      lat: double.tryParse(json['Location']?['lat']?.toString() ?? ''),
      lng: double.tryParse(json['Location']?['long']?.toString() ?? ''),
    );
  }
}

class Session {
  final SessionType type;
  final String date;
  final String? time;

  Session({
    required this.type,
    required this.date,
    this.time,
  });

  String? get startDateTimeIso => time != null ? '${date}T${time}Z' : '${date}T00:00:00Z';
}

enum SessionType {
  practice1('Practice 1', 'FP1'),
  practice2('Practice 2', 'FP2'),
  practice3('Practice 3', 'FP3'),
  sprintQualifying('Sprint Qualifying', 'SQ'),
  sprint('Sprint', 'SPR'),
  qualifying('Qualifying', 'Q'),
  race('Race', 'RACE');

  final String displayName;
  final String shortName;

  const SessionType(this.displayName, this.shortName);
}
