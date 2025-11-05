class UserModel {
  final int userId;
  final String username;
  final String fullName;
  final String email;
  final String role;
  final String? currentTaskStatus;

  UserModel({
    required this.userId,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.currentTaskStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId:
          json['user_id'] is String
              ? int.parse(json['user_id'])
              : json['user_id'],
      username: json['username'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Admin',
      currentTaskStatus: json['current_task_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'full_name': fullName,
      'email': email,
      'role': role,
      'current_task_status': currentTaskStatus,
    };
  }
}

class UserStatistics {
  final int totalTasks;
  final int assignedTasks;
  final int inProgressTasks;
  final int completedTasks;

  UserStatistics({
    required this.totalTasks,
    required this.assignedTasks,
    required this.inProgressTasks,
    required this.completedTasks,
  });

  factory UserStatistics.fromJson(Map<String, dynamic> json) {
    return UserStatistics(
      totalTasks: json['total_tasks'] ?? 0,
      assignedTasks: json['assigned_tasks'] ?? 0,
      inProgressTasks: json['in_progress_tasks'] ?? 0,
      completedTasks: json['completed_tasks'] ?? 0,
    );
  }
}
