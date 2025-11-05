class ApiConstants {
  // Base URL - Ganti sesuai device
  static const String baseUrl = 'http://localhost:8000'; // Chrome/Web
  // static const String baseUrl = 'http://10.0.2.2:8000'; // Android Emulator
  // static const String baseUrl = 'http://192.168.x.x:8000'; // Physical Device

  // Auth Endpoints
  static const String login = '$baseUrl/api/auth/login.php';
  static const String register = '$baseUrl/api/auth/register.php';

  // Profile Endpoints
  static const String getProfile = '$baseUrl/api/profile/get_profile.php';
  static const String updateProfile = '$baseUrl/api/profile/update_profile.php';

  // Home/Dashboard Endpoints
  static const String dashboard = '$baseUrl/api/home/dashboard.php';

  // Task Endpoints
  static const String getMyTasks = '$baseUrl/api/task/get_my_tasks.php';
  static const String getTask = '$baseUrl/api/task/get_task.php';
  static const String updateStatus = '$baseUrl/api/task/update_status.php';
  static const String startTask = '$baseUrl/api/task/start_task.php';
  static const String submitTask = '$baseUrl/api/task/submit_task.php';

  // Notification Endpoints
  static const String getNotifications =
      '$baseUrl/api/notification/get_notifications.php';
  static const String markAsRead = '$baseUrl/api/notification/mark_as_read.php';
  static const String markAllAsRead =
      '$baseUrl/api/notification/mark_all_as_read.php';
}

class StorageKeys {
  static const String token = 'auth_token';
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String fullName = 'full_name';
  static const String email = 'email';
  static const String role = 'role';
  static const String isLoggedIn = 'is_logged_in';
}
