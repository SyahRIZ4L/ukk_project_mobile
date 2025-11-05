class NotificationModel {
  final int notificationId;
  final int userId;
  final String type;
  final String message;
  final bool isRead;
  final String createdAt;
  final int? taskId;
  final String? taskName;

  NotificationModel({
    required this.notificationId,
    required this.userId,
    required this.type,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.taskId,
    this.taskName,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId:
          json['notification_id'] is String
              ? int.parse(json['notification_id'])
              : json['notification_id'],
      userId:
          json['user_id'] is String
              ? int.parse(json['user_id'])
              : json['user_id'],
      type: json['type'] ?? '',
      message: json['message'] ?? '',
      isRead:
          json['is_read'] == 1 ||
          json['is_read'] == '1' ||
          json['is_read'] == true,
      createdAt: json['created_at'] ?? '',
      taskId:
          json['task_id'] is String
              ? int.tryParse(json['task_id'])
              : json['task_id'],
      taskName: json['task_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'user_id': userId,
      'type': type,
      'message': message,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt,
      'task_id': taskId,
      'task_name': taskName,
    };
  }
}
