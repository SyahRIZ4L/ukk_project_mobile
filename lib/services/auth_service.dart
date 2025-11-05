import 'api_service.dart';
import 'storage_service.dart';
import '../utils/constants.dart';

class AuthService {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  // Login - PERBAIKAN: Handle response.status === 'success'
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _api.post(ApiConstants.login, {
        'username': username,
        'password': password,
      }, needsAuth: false);

      print('Login response: $response');

      // PERBAIKAN: Backend kirim 'status' bukan 'success'
      final success = response['status'] == 'success';

      if (success && response['data'] != null) {
        final data = response['data'];

        // Save token
        final token = data['token'] ?? '';
        if (token.isNotEmpty) {
          await _storage.saveToken(token);
        }

        // Save user data
        final userData = data['user'];
        if (userData != null) {
          await _storage.saveUserData(
            userId:
                userData['user_id'] is String
                    ? int.parse(userData['user_id'])
                    : (userData['user_id'] ?? 0),
            username: userData['username'] ?? '',
            fullName: userData['full_name'] ?? '',
            email: userData['email'] ?? '',
            role: userData['role'] ?? 'Admin',
          );
        }

        // Return standardized success response
        return {
          'success': true,
          'message': response['message'] ?? 'Login successful!',
        };
      }

      // Return error
      return {
        'success': false,
        'message': response['message'] ?? 'Login failed',
      };
    } catch (e) {
      return {'success': false, 'message': 'Login failed: ${e.toString()}'};
    }
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String fullName,
    required String email,
  }) async {
    try {
      final response = await _api.post(ApiConstants.register, {
        'username': username,
        'password': password,
        'full_name': fullName,
        'email': email,
        'role': 'Admin',
      }, needsAuth: false);

      final success = response['status'] == 'success';

      if (success && response['data'] != null) {
        final data = response['data'];

        // Save token if provided
        final token = data['token'] ?? '';
        if (token.isNotEmpty) {
          await _storage.saveToken(token);
        }

        // Save user data if provided
        final userData = data['user'];
        if (userData != null) {
          await _storage.saveUserData(
            userId:
                userData['user_id'] is String
                    ? int.parse(userData['user_id'])
                    : (userData['user_id'] ?? 0),
            username: userData['username'] ?? username,
            fullName: userData['full_name'] ?? fullName,
            email: userData['email'] ?? email,
            role: userData['role'] ?? 'Admin',
          );
        }

        return {
          'success': true,
          'message': response['message'] ?? 'Registration successful!',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Registration failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration failed: ${e.toString()}',
      };
    }
  }

  // Get Profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final userId = _storage.getUserId();
      if (userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      final response = await _api.post(ApiConstants.getProfile, {
        'user_id': userId,
      });

      final success = response['status'] == 'success';

      if (success && response['data'] != null) {
        return {'success': true, 'data': response['data']};
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get profile',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to get profile: ${e.toString()}',
      };
    }
  }

  // Update Profile
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
    String? username,
    String? password,
  }) async {
    try {
      final userId = _storage.getUserId();
      if (userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      final body = {'user_id': userId, 'full_name': fullName, 'email': email};

      if (username != null && username.isNotEmpty) {
        body['username'] = username;
      }
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }

      final response = await _api.post(ApiConstants.updateProfile, body);

      final success = response['status'] == 'success';

      if (success) {
        // Update local storage
        await _storage.saveUserData(
          userId: userId,
          username: username ?? _storage.getUsername() ?? '',
          fullName: fullName,
          email: email,
          role: _storage.getRole() ?? 'Admin',
        );

        return {
          'success': true,
          'message': response['message'] ?? 'Profile updated successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update profile',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update profile: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await _storage.clearAll();
  }
}
