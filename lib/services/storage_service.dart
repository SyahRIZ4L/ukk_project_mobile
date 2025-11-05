import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();
  
  SharedPreferences? _prefs;
  
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  // Token
  Future<void> saveToken(String token) async {
    await init();
    await _prefs?.setString(StorageKeys.token, token);
  }
  
  String? getToken() {
    return _prefs?.getString(StorageKeys.token);
  }
  
  Future<void> deleteToken() async {
    await init();
    await _prefs?.remove(StorageKeys.token);
  }
  
  // User Data
  Future<void> saveUserData({
    required int userId,
    required String username,
    required String fullName,
    required String email,
    required String role,
  }) async {
    await init();
    await _prefs?.setInt(StorageKeys.userId, userId);
    await _prefs?.setString(StorageKeys.username, username);
    await _prefs?.setString(StorageKeys.fullName, fullName);
    await _prefs?.setString(StorageKeys.email, email);
    await _prefs?.setString(StorageKeys.role, role);
    await _prefs?.setBool(StorageKeys.isLoggedIn, true);
  }
  
  int? getUserId() => _prefs?.getInt(StorageKeys.userId);
  String? getUsername() => _prefs?.getString(StorageKeys.username);
  String? getFullName() => _prefs?.getString(StorageKeys.fullName);
  String? getEmail() => _prefs?.getString(StorageKeys.email);
  String? getRole() => _prefs?.getString(StorageKeys.role);
  bool isLoggedIn() => _prefs?.getBool(StorageKeys.isLoggedIn) ?? false;
  
  // Clear All
  Future<void> clearAll() async {
    await init();
    await _prefs?.clear();
  }
}
