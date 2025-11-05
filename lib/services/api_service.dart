import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final StorageService _storage = StorageService();

  Map<String, String> _getHeaders({bool needsAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (needsAuth) {
      final token = _storage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    bool needsAuth = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _getHeaders(needsAuth: needsAuth),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> get(
    String url, {
    bool needsAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(url);
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(
        uri,
        headers: _getHeaders(needsAuth: needsAuth),
      );

      return _handleResponse(response);
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> put(
    String url,
    Map<String, dynamic> body, {
    bool needsAuth = true,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _getHeaders(needsAuth: needsAuth),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: ${e.toString()}'};
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        return {
          'status': 'error',
          'message': data['message'] ?? 'Request failed',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to parse response: ${e.toString()}',
      };
    }
  }

  // Static helper methods
  static Future<Map<String, dynamic>> getMyTasks({
    String? status,
    String? priority,
    int? projectId,
  }) async {
    final instance = ApiService();
    final queryParams = <String, String>{};
    
    if (status != null) queryParams['status'] = status;
    if (priority != null) queryParams['priority'] = priority;
    if (projectId != null) queryParams['project_id'] = projectId.toString();

    return await instance.get(
      'http://localhost:8000/api/task/get_my_tasks.php',
      queryParams: queryParams,
    );
  }

  static Future<Map<String, dynamic>> getTask(int taskId) async {
    final instance = ApiService();
    return await instance.get(
      'http://localhost:8000/api/task/get_task.php',
      queryParams: {'card_id': taskId.toString()},
    );
  }

  static Future<Map<String, dynamic>> updateTaskStatus({
    required int cardId,
    required String status,
  }) async {
    final instance = ApiService();
    return await instance.post(
      'http://localhost:8000/api/task/update_status.php',
      {
        'card_id': cardId,
        'status': status,
      },
    );
  }

  static Future<Map<String, dynamic>> getNotifications() async {
    final instance = ApiService();
    return await instance.get(
      'http://localhost:8000/api/notification/get_notifications.php',
    );
  }

  static Future<Map<String, dynamic>> markAsRead(int notificationId) async {
    final instance = ApiService();
    return await instance.post(
      'http://localhost:8000/api/notification/mark_as_read.php',
      {'notification_id': notificationId},
    );
  }

  static Future<Map<String, dynamic>> markAllAsRead() async {
    final instance = ApiService();
    return await instance.post(
      'http://localhost:8000/api/notification/mark_all_as_read.php',
      {},
    );
  }
}
