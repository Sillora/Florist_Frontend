// lib/data/models/user.dart
class UserModel {
  final String id, name, phone, role;
  final String? email, avatarUrl, vehicle, plateNumber;
  final bool isOnShift;
  final double rating;
  final int points;
  final int walletBalance;
  final bool isActive; // ← field ini sudah ada

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.email,
    this.avatarUrl,
    this.vehicle,
    this.plateNumber,
    this.isOnShift = false,
    this.rating = 0,
    this.points = 0,
    this.walletBalance = 0,
    this.isActive = true, // ← TAMBAHKAN BARIS INI
  });

  factory UserModel.fromJson(Map<String, dynamic> j) {
    final cp = j['courierProfile'] ?? j['courier_profile'];
    final cl = j['clientProfile'] ?? j['client_profile'];
    return UserModel(
      id: j['id'].toString(),
      name: j['name'] ?? '',
      phone: j['phone'] ?? '',
      role: j['role'] ?? 'CLIENT',
      email: j['email'],
      avatarUrl: j['avatar_url'],
      vehicle: cp?['vehicle'],
      plateNumber: cp?['plate_number'],
      isOnShift: cp?['is_on_shift'] ?? false,
      rating: (cp?['rating_avg'] ?? 0).toDouble(),
      points: cl?['points'] ?? 0,
      walletBalance: j['wallet']?['balance'] ?? 0,
      isActive: j['is_active'] ?? true, // ← TAMBAHKAN BARIS INI
    );
  }

  UserModel copyWith({
    String? name, String? phone, String? vehicle, String? plateNumber, bool? isActive,
  }) =>
      UserModel(
        id: id, name: name ?? this.name, phone: phone ?? this.phone, role: role,
        email: email, avatarUrl: avatarUrl, vehicle: vehicle ?? this.vehicle,
        plateNumber: plateNumber ?? this.plateNumber, isOnShift: isOnShift,
        rating: rating, points: points, walletBalance: walletBalance,
        isActive: isActive ?? this.isActive, // ← TAMBAHKAN
      );
}