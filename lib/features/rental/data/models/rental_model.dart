class RentalModel {
  final int id;
  final int scooterId;
  final String scooterModel;
  final String scooterAssetId;
  final String status;
  final int durationMinutes;
  final int? actualDurationMinutes;
  final double? distanceKm;
  final double baseFare;
  final double durationCost;
  final double ecoIncentive;
  final double totalCost;
  final String? routeName;
  final String? paymentMethod;
  final bool paid;
  final String startedAt;
  final String? endedAt;

  const RentalModel({
    required this.id,
    required this.scooterId,
    required this.scooterModel,
    required this.scooterAssetId,
    required this.status,
    required this.durationMinutes,
    this.actualDurationMinutes,
    this.distanceKm,
    required this.baseFare,
    required this.durationCost,
    required this.ecoIncentive,
    required this.totalCost,
    this.routeName,
    this.paymentMethod,
    required this.paid,
    required this.startedAt,
    this.endedAt,
  });

  factory RentalModel.fromJson(Map<String, dynamic> j) => RentalModel(
    id:                   j['id'] as int,
    scooterId:            j['scooterId'] as int,
    scooterModel:         j['scooterModel'] as String,
    scooterAssetId:       j['scooterAssetId'] as String,
    status:               j['status'] as String,
    durationMinutes:      (j['durationMinutes'] as num).toInt(),
    actualDurationMinutes:(j['actualDurationMinutes'] as num?)?.toInt(),
    distanceKm:           (j['distanceKm'] as num?)?.toDouble(),
    baseFare:             (j['baseFare'] as num).toDouble(),
    durationCost:         (j['durationCost'] as num).toDouble(),
    ecoIncentive:         (j['ecoIncentive'] as num?)?.toDouble() ?? 0,
    totalCost:            (j['totalCost'] as num).toDouble(),
    routeName:            j['routeName'] as String?,
    paymentMethod:        j['paymentMethod'] as String?,
    paid:                 j['paid'] as bool,
    startedAt:            j['startedAt'] as String,
    endedAt:              j['endedAt'] as String?,
  );

  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isCompleted  => status == 'COMPLETED';
  bool get isCancelled  => status == 'CANCELLED';

  String get displayName => routeName ?? '${scooterModel.split(' ').first} Ride';
}
