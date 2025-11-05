import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/task_model.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../widgets/task_card.dart';
import '../task/task_detail_screen.dart';
import '../task/task_list_screen.dart';
import '../notification/notification_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storage = StorageService();
  int _selectedIndex = 0;

  // Dashboard Data
  Map<String, dynamic>? _dashboardData;
  List<TaskModel> _newTasks = [];
  List<TaskModel> _historyTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);

    try {
      final userId = _storage.getUserId();
      if (userId == null) return;

      final response = await _apiService.post(ApiConstants.dashboard, {
        'user_id': userId,
      });

      if (response['status'] == 'success' &&
          response['data'] != null &&
          mounted) {
        final data = response['data'];

        setState(() {
          _dashboardData = data;

          // Parse new tasks
          if (data['new_tasks'] != null) {
            _newTasks =
                (data['new_tasks'] as List)
                    .map((task) => TaskModel.fromJson(task))
                    .toList();
          }

          // Parse history tasks
          if (data['history_tasks'] != null) {
            _historyTasks =
                (data['history_tasks'] as List)
                    .map((task) => TaskModel.fromJson(task))
                    .toList();
          }

          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Failed to load dashboard',
          backgroundColor: AppTheme.errorColor,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          const TaskListScreen(),
          const NotificationScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            title: const Text('Dashboard'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadDashboard,
              ),
            ],
          ),

          // Content
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // User Greeting
                  _buildGreeting(),
                  const SizedBox(height: 24),

                  // Time Tracking Cards
                  _buildTimeTrackingCards(),
                  const SizedBox(height: 24),

                  // Task Statistics
                  _buildTaskStatistics(),
                  const SizedBox(height: 24),

                  // New Tasks Section
                  _buildNewTasksSection(),
                  const SizedBox(height: 24),

                  // History Tasks Section
                  _buildHistoryTasksSection(),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    final fullName = _storage.getFullName() ?? 'User';
    final hour = DateTime.now().hour;
    String greeting = 'Good Morning';
    if (hour >= 12 && hour < 18) greeting = 'Good Afternoon';
    if (hour >= 18) greeting = 'Good Evening';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          fullName,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeTrackingCards() {
    final timeTracking = _dashboardData?['time_tracking'];

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Projects',
            timeTracking?['total_projects']?.toString() ?? '0',
            Icons.folder,
            AppTheme.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Completed',
            timeTracking?['completed_projects']?.toString() ?? '0',
            Icons.check_circle,
            AppTheme.successColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Avg Days',
            timeTracking?['avg_completion_days']?.toString() ?? '0',
            Icons.timer,
            AppTheme.accentColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskStatistics() {
    final stats = _dashboardData?['task_statistics'];

    // Backend returns: assigned_tasks, in_progress_tasks, completed_tasks, review_tasks
    // Map ke UI yang lebih user-friendly
    final todo = stats?['assigned_tasks'] ?? 0;
    final inProgress = stats?['in_progress_tasks'] ?? 0;
    final review = stats?['review_tasks'] ?? 0;
    final done = stats?['completed_tasks'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'To Do',
                    todo.toString(),
                    AppTheme.statusTodo,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'In Progress',
                    inProgress.toString(),
                    AppTheme.statusInProgress,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Review',
                    review.toString(),
                    AppTheme.statusReview,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Done',
                    done.toString(),
                    AppTheme.statusDone,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'New Tasks (Last 7 Days)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (_newTasks.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No new tasks')),
            ),
          )
        else
          ..._newTasks.map(
            (task) => TaskCard(
              task: task,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailScreen(task: task),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildHistoryTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'History (Last 30 Days)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (_historyTasks.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No history tasks')),
            ),
          )
        else
          ..._historyTasks.map(
            (task) => TaskCard(
              task: task,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailScreen(task: task),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
