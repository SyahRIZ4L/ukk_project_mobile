import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_button.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storage = StorageService();
  bool _isLoading = false;
  late TaskModel _currentTask;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isLoading = true);

    try {
      final userId = _storage.getUserId();
      final response = await _apiService.post(ApiConstants.updateStatus, {
        'task_id': _currentTask.taskId,
        'user_id': userId,
        'status': newStatus,
      });

      if (response['status'] == 'success' && mounted) {
        Fluttertoast.showToast(
          msg: 'Status updated successfully',
          backgroundColor: AppTheme.successColor,
        );

        setState(() {
          _currentTask = TaskModel(
            taskId: _currentTask.taskId,
            taskName: _currentTask.taskName,
            description: _currentTask.description,
            status: newStatus,
            priority: _currentTask.priority,
            startDate: _currentTask.startDate,
            dueDate: _currentTask.dueDate,
            submitDate: _currentTask.submitDate,
            assignedTo: _currentTask.assignedTo,
            assignedToName: _currentTask.assignedToName,
            projectId: _currentTask.projectId,
            projectName: _currentTask.projectName,
          );
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: response['message'] ?? 'Failed to update status',
          backgroundColor: AppTheme.errorColor,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Error updating status',
          backgroundColor: AppTheme.errorColor,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: const Text('Task Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Name
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _currentTask.taskName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _buildPriorityBadge(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildStatusBadge(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentTask.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Dates & Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (_currentTask.projectName != null)
                      _buildInfoRow(
                        Icons.folder,
                        'Project',
                        _currentTask.projectName!,
                      ),
                    if (_currentTask.assignedToName != null)
                      _buildInfoRow(
                        Icons.person,
                        'Assigned To',
                        _currentTask.assignedToName!,
                      ),
                    if (_currentTask.startDate != null)
                      _buildInfoRow(
                        Icons.play_arrow,
                        'Start Date',
                        _formatDate(_currentTask.startDate!),
                      ),
                    if (_currentTask.dueDate != null)
                      _buildInfoRow(
                        Icons.calendar_today,
                        'Due Date',
                        _formatDate(_currentTask.dueDate!),
                      ),
                    if (_currentTask.submitDate != null)
                      _buildInfoRow(
                        Icons.check,
                        'Submit Date',
                        _formatDate(_currentTask.submitDate!),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Update Status Buttons
            const Text(
              'Update Status',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_currentTask.status.toLowerCase() != 'in progress')
                  CustomButton(
                    text: 'Start Task',
                    backgroundColor: AppTheme.statusInProgress,
                    onPressed: () => _updateStatus('in progress'),
                    isLoading: _isLoading,
                  ),
                if (_currentTask.status.toLowerCase() == 'in progress')
                  CustomButton(
                    text: 'Submit for Review',
                    backgroundColor: AppTheme.statusReview,
                    onPressed: () => _updateStatus('review'),
                    isLoading: _isLoading,
                  ),
                if (_currentTask.status.toLowerCase() != 'done')
                  CustomButton(
                    text: 'Mark as Done',
                    backgroundColor: AppTheme.statusDone,
                    onPressed: () => _updateStatus('done'),
                    isLoading: _isLoading,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.getPriorityColor(
          _currentTask.priority,
        ).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _currentTask.priority.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.getPriorityColor(_currentTask.priority),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.getStatusColor(_currentTask.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppTheme.getStatusLabel(_currentTask.status),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.getStatusColor(_currentTask.status),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
