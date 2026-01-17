import 'package:flutter/material.dart';
import '../utilities/preference_utils.dart';
import '../models/user_model.dart';

class AuthViewModel with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Simple username/password login with role support
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Check credentials for admin
      if (username == 'admin' && password == 'admin123') {
        // Admin login - save token and role to persistence
        await PreferenceUtils.setString('auth_token', 'admin_session_token');
        await PreferenceUtils.setString('username', username);
        await PreferenceUtils.setBool('is_admin', true);

        _isLoading = false;
        notifyListeners();
        return true;
      }
      // Check credentials for regular user
      else if (username == 'user' && password == '1234') {
        // Regular user login - save token to persistence
        await PreferenceUtils.setString('auth_token', 'user_session_token');
        await PreferenceUtils.setString('username', username);
        await PreferenceUtils.setBool('is_admin', false);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Failed - set error
        _errorMessage = 'Invalid credentials';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout - clear token and role
  Future<void> logout() async {
    await PreferenceUtils.remove('auth_token');
    await PreferenceUtils.remove('username');
    await PreferenceUtils.remove('is_admin');
    notifyListeners();
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    final token = PreferenceUtils.getString('auth_token');
    return token != null && token.isNotEmpty;
  }

  // Check if current user is admin
  static bool isAdmin() {
    final isAdmin = PreferenceUtils.getBool('is_admin');
    return isAdmin ?? false;
  }

  // Get logged in username
  static String? getUsername() {
    return PreferenceUtils.getString('username');
  }

  // Get current user role
  static UserRole getUserRole() {
    return isAdmin() ? UserRole.admin : UserRole.user;
  }
}
