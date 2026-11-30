class HistoryModel {
  final String id;
  final String userId;
  final String requestId;
  final String title;
  final String date;
  final String points;
  final String iconName;
  final String createdAt;

  const HistoryModel({
    required this.id,
    this.userId = '',
    this.requestId = '',
    required this.title,
    required this.date,
    required this.points,
    this.iconName = 'laptop',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'request_id': requestId,
      'title': title,
      'date': date,
      'points': points,
      'icon_name': iconName,
      'created_at': createdAt,
    };
  }

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      requestId: map['request_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      points: map['points']?.toString() ?? '+50 Points',
      iconName: map['icon_name']?.toString() ?? 'laptop',
      createdAt: map['created_at']?.toString() ?? '',
    );
  }
}
