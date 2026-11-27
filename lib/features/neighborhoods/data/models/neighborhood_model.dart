class NeighborhoodModel {
  final int id;
  final String nameAr;
  final double lat;
  final double lng;

  const NeighborhoodModel({
    required this.id,
    required this.nameAr,
    required this.lat,
    required this.lng,
  });

  factory NeighborhoodModel.fromJson(Map<String, dynamic> json) {
    return NeighborhoodModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nameAr: (json['nameAr'] as String?) ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameAr': nameAr,
        'lat': lat,
        'lng': lng,
      };

  NeighborhoodModel copyWith({
    int? id,
    String? nameAr,
    double? lat,
    double? lng,
  }) {
    return NeighborhoodModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeighborhoodModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
