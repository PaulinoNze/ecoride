class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final String status;
  final double co2Saved;
  final double greenKm;
  final int ecoLevel;
  final double ecoRating;
  final String? createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    required this.role,
    required this.status,
    required this.co2Saved,
    required this.greenKm,
    required this.ecoLevel,
    required this.ecoRating,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:        j['id'] as int,
    fullName:  j['fullName'] as String,
    email:     j['email'] as String,
    phone:     j['phone'] as String?,
    avatarUrl: j['avatarUrl'] as String?,
    role:      j['role'] as String,
    status:    j['status'] as String,
    co2Saved:  (j['co2Saved'] as num?)?.toDouble() ?? 0,
    greenKm:   (j['greenKm'] as num?)?.toDouble() ?? 0,
    ecoLevel:  (j['ecoLevel'] as num?)?.toInt() ?? 1,
    ecoRating: (j['ecoRating'] as num?)?.toDouble() ?? 5.0,
    createdAt: j['createdAt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'fullName': fullName, 'email': email,
    'phone': phone, 'avatarUrl': avatarUrl, 'role': role,
    'status': status, 'co2Saved': co2Saved, 'greenKm': greenKm,
    'ecoLevel': ecoLevel, 'ecoRating': ecoRating, 'createdAt': createdAt,
  };

  String get initials => fullName.trim().split(' ')
      .where((w) => w.isNotEmpty).take(2)
      .map((w) => w[0].toUpperCase()).join();

  String get ecoTitle {
    if (ecoLevel >= 5) return 'Eco-Warrior Level $ecoLevel';
    if (ecoLevel >= 3) return 'Green Rider Level $ecoLevel';
    return 'EcoRide Member';
  }
}
