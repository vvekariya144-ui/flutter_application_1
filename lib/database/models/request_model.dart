class RequestModel {
  final String id;
  final String userId;
  final String user;
  final String userPhone;
  final String category;
  final String item;
  final String address;
  final String dateTime;
  final String quantityWeight;
  final String note;
  final String status; // 'Pending', 'Accepted', 'Completed', 'Rejected'
  final double totalPrice;
  final int rewardPoints;
  final String createdAt;

  const RequestModel({
    required this.id,
    this.userId = '',
    required this.user,
    this.userPhone = '+91 9876543210',
    required this.category,
    required this.item,
    required this.address,
    this.dateTime = '25 May, 10:00 AM',
    this.quantityWeight = 'Quantity: 1 unit | Est. Weight: 2.5 kg',
    this.note = '"Old Dell Laptop, screen broken but battery intact."',
    this.status = 'Pending',
    this.totalPrice = 390.0,
    this.rewardPoints = 50,
    required this.createdAt,
  });

  RequestModel copyWith({
    String? id,
    String? userId,
    String? user,
    String? userPhone,
    String? category,
    String? item,
    String? address,
    String? dateTime,
    String? quantityWeight,
    String? note,
    String? status,
    double? totalPrice,
    int? rewardPoints,
    String? createdAt,
  }) {
    return RequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      userPhone: userPhone ?? this.userPhone,
      category: category ?? this.category,
      item: item ?? this.item,
      address: address ?? this.address,
      dateTime: dateTime ?? this.dateTime,
      quantityWeight: quantityWeight ?? this.quantityWeight,
      note: note ?? this.note,
      status: status ?? this.status,
      totalPrice: totalPrice ?? this.totalPrice,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'user': user,
      'user_phone': userPhone,
      'category': category,
      'item': item,
      'address': address,
      'date_time': dateTime,
      'quantity_weight': quantityWeight,
      'note': note,
      'status': status,
      'total_price': totalPrice,
      'reward_points': rewardPoints,
      'created_at': createdAt,
    };
  }

  factory RequestModel.fromMap(Map<String, dynamic> map) {
    return RequestModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      user: map['user']?.toString() ?? '',
      userPhone: map['user_phone']?.toString() ?? '+91 9876543210',
      category: map['category']?.toString() ?? '',
      item: map['item']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      dateTime: map['date_time']?.toString() ?? '',
      quantityWeight: map['quantity_weight']?.toString() ?? '',
      note: map['note']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Pending',
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0.0,
      rewardPoints: (map['reward_points'] as num?)?.toInt() ?? 0,
      createdAt: map['created_at']?.toString() ?? '',
    );
  }
}
