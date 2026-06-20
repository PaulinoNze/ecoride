class ScooterModel {
  final int id;
  final String assetId;
  final String model;
  final String status;
  final int batteryLevel;
  final double rangeKm;
  final int maxSpeedKmh;
  final double? latitude;
  final double? longitude;
  final String? lastLocation;
  final double pricePerMinute;
  final double unlockFee;
  final double? distanceMeters;

  const ScooterModel({
    required this.id,
    required this.assetId,
    required this.model,
    required this.status,
    required this.batteryLevel,
    required this.rangeKm,
    required this.maxSpeedKmh,
    this.latitude,
    this.longitude,
    this.lastLocation,
    required this.pricePerMinute,
    required this.unlockFee,
    this.distanceMeters,
  });

  factory ScooterModel.fromJson(Map<String, dynamic> j) => ScooterModel(
    id:             j['id'] as int,
    assetId:        j['assetId'] as String,
    model:          j['model'] as String,
    status:         j['status'] as String,
    batteryLevel:   (j['batteryLevel'] as num).toInt(),
    rangeKm:        (j['rangeKm'] as num).toDouble(),
    maxSpeedKmh:    (j['maxSpeedKmh'] as num).toInt(),
    latitude:       (j['latitude'] as num?)?.toDouble(),
    longitude:      (j['longitude'] as num?)?.toDouble(),
    lastLocation:   j['lastLocation'] as String?,
    pricePerMinute: (j['pricePerMinute'] as num).toDouble(),
    unlockFee:      (j['unlockFee'] as num).toDouble(),
    distanceMeters: (j['distanceMeters'] as num?)?.toDouble(),
  );

  bool get isAvailable => status == 'AVAILABLE';

  String get distanceLabel {
    if (distanceMeters == null) return '';
    if (distanceMeters! < 1000) return '${distanceMeters!.toInt()}m away';
    return '${(distanceMeters! / 1000).toStringAsFixed(1)}km away';
  }

  String get batteryLabel => '$batteryLevel%';

  double estimateCost(int minutes) =>
      unlockFee + pricePerMinute * minutes;
}
