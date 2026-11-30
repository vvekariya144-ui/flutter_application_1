class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role; // 'user' or 'admin'
  final bool isActive;
  final String address;
  final int rewardPoints;
  final double totalEarnings;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.role = 'user',
    this.isActive = true,
    this.address = '',
    this.rewardPoints = 0,
    this.totalEarnings = 0.0,
    required this.createdAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? password,
    String? role,
    bool? isActive,
    String? address,
    int? rewardPoints,
    double? totalEarnings,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      address: address ?? this.address,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'is_active': isActive ? 1 : 0,
      'address': address,
      'reward_points': rewardPoints,
      'total_earnings': totalEarnings,
      'created_at': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      password: '',
      role: map['role']?.toString() ?? 'user',
      isActive: map['is_active'] == 1 || map['is_active'] == true,
      address: map['address']?.toString() ?? '',
      rewardPoints: (map['reward_points'] as num?)?.toInt() ?? 0,
      totalEarnings: (map['total_earnings'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at']?.toString() ?? '',
    );
  }
}
