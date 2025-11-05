import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/task_model.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/task_card.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<TaskModel> _tasks = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);

    try {
      final response = await ApiService.getMyTasks(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );

      print('Task list response: $response'); // Debug

      if (response['status'] == 'success' && mounted) {
        final data = response['data'];
        if (data != null && data['tasks'] != null) {
          setState(() {
            _tasks = (data['tasks'] as List)
                .map((task) => TaskModel.fromJson(task))
                .toList();
            _isLoading = false;
          });
          print('Loaded ${_tasks.length} tasks'); // Debug
        } else {
          setState(() {
            _tasks = [];
            _isLoading = false;
          });
          print('No tasks in response'); // Debug
        }
      } else {
        setState(() => _isLoading = false);
        print('Error: ${response['message']}'); // Debug
      }
    } catch (e) {
      print('Exception loading tasks: $e'); // Debug
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Failed to load tasks: $e',
          backgroundColor: AppTheme.errorColor,
        );
      }
    }
  }

  List<TaskModel> get _filteredTasks {
    if (_selectedStatus == 'all') return _tasks;
    return _tasks
        .where((task) => task.status.toLowerCase() == _selectedStatus)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('To Do', 'todo'),
                _buildFilterChip('In Progress', 'in progress'),
                _buildFilterChip('Review', 'review'),
                _buildFilterChip('Done', 'done'),
              ],
            ),
          ),

          // Task List
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                      onRefresh: _loadTasks,
                      child:
                          _filteredTasks.isEmpty
                              ? const Center(child: Text('No tasks found'))
                              : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredTasks.length,
                                itemBuilder: (context, index) {
                                  final task = _filteredTasks[index];
                                  return TaskCard(
                                    task: task,
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  TaskDetailScreen(task: task),
                                        ),
                                      );
                                      _loadTasks(); // Reload after returning
                                    },
                                  );
                                },
                              ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedStatus = value);
        },
        selectedColor: AppTheme.primaryColor.withOpacity(0.2),
        checkmarkColor: AppTheme.primaryColor,
      ),
    );
  }
}
