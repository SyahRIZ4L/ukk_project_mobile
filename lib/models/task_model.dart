class TaskModel {
  final int taskId;
  final String taskName;
  final String description;
  final String status;
  final String priority;
  final String? startDate;
  final String? dueDate;
  final String? submitDate;
  final int? assignedTo;
  final String? assignedToName;
  final int? projectId;
  final String? projectName;
  final String? boardName;
  final String? createdByName;
  final double? estimatedHours;
  final double? actualHours;

  // Getters for compatibility with backend response
  int get cardId => taskId;
  String get cardTitle => taskName;

  TaskModel({
    required this.taskId,
    required this.taskName,
    required this.description,
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
    this.submitDate,
    this.assignedTo,
    this.assignedToName,
    this.projectId,
    this.projectName,
    this.boardName,
    this.createdByName,
    this.estimatedHours,
    this.actualHours,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      // Support both card_id and task_id
      taskId:
          json['card_id'] is String
              ? int.parse(json['card_id'])
              : json['card_id'] ?? 
                (json['task_id'] is String
                    ? int.parse(json['task_id'])
                    : json['task_id']),
      // Support both card_title and task_name
      taskName: json['card_title'] ?? json['task_name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'todo',
      priority: json['priority'] ?? 'medium',
      startDate: json['start_date'] ?? json['started_at'],
      dueDate: json['due_date'],
      submitDate: json['submit_date'] ?? json['completed_at'],
      assignedTo:
          json['assigned_to'] is String
              ? int.tryParse(json['assigned_to'])
              : json['assigned_to'],
      assignedToName: json['assigned_to_name'] ?? json['created_by_name'],
      projectId:
          json['project_id'] is String
              ? int.tryParse(json['project_id'])
              : json['project_id'],
      projectName: json['project_name'],
      boardName: json['board_name'],
      createdByName: json['created_by_name'],
      estimatedHours: json['estimated_hours'] is String
          ? double.tryParse(json['estimated_hours'])
          : json['estimated_hours']?.toDouble(),
      actualHours: json['actual_hours'] is String
          ? double.tryParse(json['actual_hours'])
          : json['actual_hours']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'task_id': taskId,
      'task_name': taskName,
      'description': description,
      'status': status,
      'priority': priority,
      'start_date': startDate,
      'due_date': dueDate,
      'submit_date': submitDate,
      'assigned_to': assignedTo,
      'assigned_to_name': assignedToName,
      'project_id': projectId,
      'project_name': projectName,
    };
  }
}
