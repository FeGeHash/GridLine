class Race {
  final String season;
  final int round;
  final String raceName;
  final Circuit circuit;
  final String date;
  final String? time;

  // Session dates from Ergast API
  final String? firstPracticeDate;
  final String? firstPracticeTime;
  final String? secondPracticeDate;
  final String? secondPracticeTime;
  final String? thirdPracticeDate;
  final String? thirdPracticeTime;
  final String? qualifyingDate;
  final String? qualifyingTime;
  final String? shootoutDate, shootoutTime;
  DateTime? get shootoutDateTime => _parseDateTime(shootoutDate, shootoutTime);
  final String? sprintDate;
  final String? sprintTime;

  Race({
    required this.season,
    required this.round,
    required this.raceName,
    required this.circuit,
    required this.date,
    this.time,
    this.firstPracticeDate,
    this.firstPracticeTime,
    this.secondPracticeDate,
    this.secondPracticeTime,
    this.thirdPracticeDate,
    this.thirdPracticeTime,
    this.qualifyingDate,
    this.qualifyingTime,
    this.shootoutDate,
    this.shootoutTime,
    this.sprintDate,
    this.sprintTime,
  });

  DateTime? get firstPracticeDateTime =>
      _parseDateTime(firstPracticeDate, firstPracticeTime);
  DateTime? get secondPracticeDateTime =>
      _parseDateTime(secondPracticeDate, secondPracticeTime);
  DateTime? get thirdPracticeDateTime =>
      _parseDateTime(thirdPracticeDate, thirdPracticeTime);
  DateTime? get qualifyingDateTime =>
      _parseDateTime(qualifyingDate, qualifyingTime);
  DateTime? get sprintDateTime => _parseDateTime(sprintDate, sprintTime);
  DateTime? get raceDateTime => _parseDateTime(date, time);

  DateTime? _parseDateTime(String? dateStr, String? timeStr) {
    if (dateStr == null) return null;
    try {
      final time = (timeStr ?? '00:00:00').replaceFirst(RegExp(r'Z$'), '');
      return DateTime.parse('${dateStr}T${time}Z');
    } catch (_) {
      return null;
    }
  }

  factory Race.fromJson(Map<String, dynamic> json) {
    return Race(
      season: json['season'] ?? '',
      round: int.tryParse(json['round']?.toString() ?? '0') ?? 0,
      raceName: json['raceName'] ?? '',
      circuit: Circuit.fromJson(json['Circuit'] ?? {}),
      date: json['date'] ?? '',
      time: json['time'],
      firstPracticeDate: json['FirstPractice']?['date'],
      firstPracticeTime: json['FirstPractice']?['time'],
      secondPracticeDate: json['SecondPractice']?['date'],
      secondPracticeTime: json['SecondPractice']?['time'],
      thirdPracticeDate: json['ThirdPractice']?['date'],
      thirdPracticeTime: json['ThirdPractice']?['time'],
      qualifyingDate: json['Qualifying']?['date'],
      qualifyingTime: json['Qualifying']?['time'],
      shootoutDate:
          (json['SprintQualifying'] ?? json['SprintShootout'])?['date'],
      shootoutTime:
          (json['SprintQualifying'] ?? json['SprintShootout'])?['time'],
      sprintDate: json['Sprint']?['date'],
      sprintTime: json['Sprint']?['time'],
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

  String? get startDateTimeIso => time != null
      ? '${date}T${time!.replaceFirst(RegExp(r"Z$"), "")}Z'
      : '${date}T00:00:00Z';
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
