import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/notification_model.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../widgets/notification_card.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storage = StorageService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);

    try {
      final userId = _storage.getUserId();
      if (userId == null) return;

      final response = await _apiService.post(ApiConstants.getNotifications, {
        'user_id': userId,
      });

      if (response['status'] == 'success' &&
          response['data'] != null &&
          mounted) {
        setState(() {
          _notifications =
              (response['data'] as List)
                  .map((notif) => NotificationModel.fromJson(notif))
                  .toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Failed to load notifications',
          backgroundColor: AppTheme.errorColor,
        );
      }
    }
  }

  Future<void> _markAsRead(int notificationId) async {
    try {
      await _apiService.post(ApiConstants.markAsRead, {
        'notification_id': notificationId,
      });

      _loadNotifications();
    } catch (e) {
      // Ignore error
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final userId = _storage.getUserId();
      if (userId == null) return;

      final response = await _apiService.post(ApiConstants.markAllAsRead, {
        'user_id': userId,
      });

      if (response['status'] == 'success') {
        Fluttertoast.showToast(
          msg: 'All notifications marked as read',
          backgroundColor: AppTheme.successColor,
        );
        _loadNotifications();
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to mark all as read',
        backgroundColor: AppTheme.errorColor,
      );
    }
  }

  List<NotificationModel> get _filteredNotifications {
    if (_filter == 'unread') {
      return _notifications.where((n) => !n.isRead).toList();
    }
    return _notifications;
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications ${_unreadCount > 0 ? "($_unreadCount)" : ""}',
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text('Mark all read'),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter
          SizedBox(
            height: 50,
            child: Row(
              children: [
                const SizedBox(width: 16),
                FilterChip(
                  label: const Text('All'),
                  selected: _filter == 'all',
                  onSelected: (selected) {
                    setState(() => _filter = 'all');
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Unread ($_unreadCount)'),
                  selected: _filter == 'unread',
                  onSelected: (selected) {
                    setState(() => _filter = 'unread');
                  },
                ),
              ],
            ),
          ),

          // Notification List
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                      onRefresh: _loadNotifications,
                      child:
                          _filteredNotifications.isEmpty
                              ? const Center(child: Text('No notifications'))
                              : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredNotifications.length,
                                itemBuilder: (context, index) {
                                  final notification =
                                      _filteredNotifications[index];
                                  return NotificationCard(
                                    notification: notification,
                                    onTap: () {
                                      if (!notification.isRead) {
                                        _markAsRead(
                                          notification.notificationId,
                                        );
                                      }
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
}
