class Constructor {
  final String constructorId;
  final String name;
  final String? nationality;
  final int? position;
  final double? points;
  final int? wins;

  Constructor({
    required this.constructorId,
    required this.name,
    this.nationality,
    this.position,
    this.points,
    this.wins,
  });

  factory Constructor.fromJson(Map<String, dynamic> json) {
    return Constructor(
      constructorId: json['constructorId'] ?? '',
      name: json['name'] ?? '',
      nationality: json['nationality'],
    );
  }
}
