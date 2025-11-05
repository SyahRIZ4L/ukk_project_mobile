class ProjectModel {
  final int projectId;
  final String projectName;
  final String description;
  final String status;
  final String? startDate;
  final String? endDate;

  ProjectModel({
    required this.projectId,
    required this.projectName,
    required this.description,
    required this.status,
    this.startDate,
    this.endDate,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      projectId:
          json['project_id'] is String
              ? int.parse(json['project_id'])
              : json['project_id'],
      projectName: json['project_name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'active',
      startDate: json['start_date'],
      endDate: json['end_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'project_id': projectId,
      'project_name': projectName,
      'description': description,
      'status': status,
      'start_date': startDate,
      'end_date': endDate,
    };
  }
}
