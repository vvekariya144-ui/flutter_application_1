class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String time;
  final String iconName; // 'check_circle', 'stars', 'local_shipping'
  final bool isRead;
  final String createdAt;

  const NotificationModel({
    required this.id,
    this.userId = '',
    required this.title,
    required this.time,
    this.iconName = 'check_circle',
    this.isRead = false,
    required this.createdAt,
  });

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? time,
    String? iconName,
    bool? isRead,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      time: time ?? this.time,
      iconName: iconName ?? this.iconName,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'time': time,
      'icon_name': iconName,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      iconName: map['icon_name']?.toString() ?? 'check_circle',
      isRead: map['is_read'] == 1 || map['is_read'] == true,
      createdAt: map['created_at']?.toString() ?? '',
    );
  }
}
