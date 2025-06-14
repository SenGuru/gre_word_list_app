import 'package:gre_word_list_app/SharedPrefs.dart';
import 'dart:convert';

class AuthResult {
  final bool success;
  final String? message;
  final String? error;
  final Map<String, dynamic>? user;

  AuthResult({
    required this.success,
    this.message,
    this.error,
    this.user,
  });
}

class AuthService {
  static const String _userKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _usersKey = 'registered_users';

  // Check if user is logged in
  static bool isLoggedIn() {
    return SharedPrefsHelper.getBool(_isLoggedInKey, defaultValue: false);
  }
  // Add this method to your auth_service.dart file

// Check if user needs onboarding (new user who hasn't completed it)
// Add this to your auth_service.dart file - complete method


// Add this method to your AuthService class
static Future<bool> needsOnboarding() async {
  if (!isLoggedIn()) return false;
  
  final user = await getCurrentUser();
  if (user == null) return false;
  
  // Check if onboarding was completed
  final onboardingCompleted = SharedPrefsHelper.getBool('onboarding_completed', defaultValue: false);
  
  // Check if this is a newly registered user (created within last 5 minutes)
  final userCreatedAt = user['createdAt'] as String?;
  if (userCreatedAt != null) {
    try {
      final createdDate = DateTime.parse(userCreatedAt);
      final now = DateTime.now();
      final isNewUser = now.difference(createdDate).inMinutes < 5;
      
      return isNewUser && !onboardingCompleted;
    } catch (e) {
      // If date parsing fails, check only onboarding completion
      return !onboardingCompleted;
    }
  }
  
  return !onboardingCompleted;
}

  // Get current user
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    if (!isLoggedIn()) {
      return null;
    }
    
    final userJson = SharedPrefsHelper.getString(_userKey);
    if (userJson != null) {
      try {
        return json.decode(userJson);
      } catch (e) {
        print('Error parsing user data: $e');
        return null;
      }
    }
    return null;
  }

  // Register new user
  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      if (name.trim().isEmpty) {
        return AuthResult(success: false, error: 'Name is required');
      }
      if (email.trim().isEmpty) {
        return AuthResult(success: false, error: 'Email is required');
      }
      if (password.isEmpty) {
        return AuthResult(success: false, error: 'Password is required');
      }
      if (password.length < 6) {
        return AuthResult(success: false, error: 'Password must be at least 6 characters');
      }

      // Check if user already exists
      final existingUsers = _getRegisteredUsers();
      if (existingUsers.any((user) => user['email'].toLowerCase() == email.toLowerCase())) {
        return AuthResult(success: false, error: 'Email already registered');
      }

      // Create new user
      final newUser = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password, // In production, this should be hashed
        'createdAt': DateTime.now().toIso8601String(),
      };

      // Add to users list
      existingUsers.add(newUser);
      await _saveRegisteredUsers(existingUsers);

      // Log in the user
      await _setCurrentUser(newUser);

      return AuthResult(
        success: true,
        message: 'Account created successfully',
        user: newUser,
      );
    } catch (e) {
      print('Registration error: $e');
      return AuthResult(success: false, error: 'Registration failed');
    }
  }

  // Login user
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      if (email.trim().isEmpty) {
        return AuthResult(success: false, error: 'Email is required');
      }
      if (password.isEmpty) {
        return AuthResult(success: false, error: 'Password is required');
      }

      // Find user
      final users = _getRegisteredUsers();
      final user = users.firstWhere(
        (user) => user['email'].toLowerCase() == email.trim().toLowerCase(),
        orElse: () => <String, dynamic>{},
      );

      if (user.isEmpty) {
        return AuthResult(success: false, error: 'User not found');
      }

      // Check password
      if (user['password'] != password) {
        return AuthResult(success: false, error: 'Invalid password');
      }

      // Log in the user
      await _setCurrentUser(user);

      return AuthResult(
        success: true,
        message: 'Login successful',
        user: user,
      );
    } catch (e) {
      print('Login error: $e');
      return AuthResult(success: false, error: 'Login failed');
    }
  }

  // Logout user
  static Future<void> logout() async {
    await SharedPrefsHelper.saveBool(_isLoggedInKey, false);
    await SharedPrefsHelper.removeKey(_userKey);
  }

  // Reset password (simplified version for demo)
  static Future<AuthResult> resetPassword({
    required String email,
  }) async {
    try {
      // Validate input
      if (email.trim().isEmpty) {
        return AuthResult(success: false, error: 'Email is required');
      }

      // Find user
      final users = _getRegisteredUsers();
      final userIndex = users.indexWhere(
        (user) => user['email'].toLowerCase() == email.trim().toLowerCase(),
      );

      if (userIndex == -1) {
        return AuthResult(success: false, error: 'User not found');
      }

      // In a real app, you'd send an email with reset link
      // For demo purposes, we'll just generate a new temporary password
      const newPassword = 'temp123';
      users[userIndex]['password'] = newPassword;
      await _saveRegisteredUsers(users);

      return AuthResult(
        success: true,
        message: 'Password reset successful. New password: $newPassword',
      );
    } catch (e) {
      print('Reset password error: $e');
      return AuthResult(success: false, error: 'Password reset failed');
    }
  }

  // Update user profile
  static Future<AuthResult> updateProfile({
    required String name,
    String? email,
  }) async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return AuthResult(success: false, error: 'User not logged in');
      }

      // Validate input
      if (name.trim().isEmpty) {
        return AuthResult(success: false, error: 'Name is required');
      }

      // Update user data
      final updatedUser = Map<String, dynamic>.from(currentUser);
      updatedUser['name'] = name.trim();
      if (email != null && email.trim().isNotEmpty) {
        updatedUser['email'] = email.trim().toLowerCase();
      }
      updatedUser['updatedAt'] = DateTime.now().toIso8601String();

      // Update in users list
      final users = _getRegisteredUsers();
      final userIndex = users.indexWhere(
        (user) => user['id'] == currentUser['id'],
      );

      if (userIndex != -1) {
        users[userIndex] = updatedUser;
        await _saveRegisteredUsers(users);
      }

      // Update current user
      await _setCurrentUser(updatedUser);

      return AuthResult(
        success: true,
        message: 'Profile updated successfully',
        user: updatedUser,
      );
    } catch (e) {
      print('Update profile error: $e');
      return AuthResult(success: false, error: 'Profile update failed');
    }
  }

  // Change password
  static Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return AuthResult(success: false, error: 'User not logged in');
      }

      // Validate current password
      if (currentUser['password'] != currentPassword) {
        return AuthResult(success: false, error: 'Current password is incorrect');
      }

      // Validate new password
      if (newPassword.length < 6) {
        return AuthResult(success: false, error: 'New password must be at least 6 characters');
      }

      // Update password
      final updatedUser = Map<String, dynamic>.from(currentUser);
      updatedUser['password'] = newPassword;
      updatedUser['updatedAt'] = DateTime.now().toIso8601String();

      // Update in users list
      final users = _getRegisteredUsers();
      final userIndex = users.indexWhere(
        (user) => user['id'] == currentUser['id'],
      );

      if (userIndex != -1) {
        users[userIndex] = updatedUser;
        await _saveRegisteredUsers(users);
      }

      // Update current user
      await _setCurrentUser(updatedUser);

      return AuthResult(
        success: true,
        message: 'Password changed successfully',
        user: updatedUser,
      );
    } catch (e) {
      print('Change password error: $e');
      return AuthResult(success: false, error: 'Password change failed');
    }
  }

  // Delete account
  static Future<AuthResult> deleteAccount() async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return AuthResult(success: false, error: 'User not logged in');
      }

      // Remove from users list
      final users = _getRegisteredUsers();
      users.removeWhere((user) => user['id'] == currentUser['id']);
      await _saveRegisteredUsers(users);

      // Logout
      await logout();

      return AuthResult(
        success: true,
        message: 'Account deleted successfully',
      );
    } catch (e) {
      print('Delete account error: $e');
      return AuthResult(success: false, error: 'Account deletion failed');
    }
  }

  // Private helper methods
  static List<Map<String, dynamic>> _getRegisteredUsers() {
    final usersJson = SharedPrefsHelper.getStringList(_usersKey, defaultValue: []);
    return usersJson!.map((userStr) {
      try {
        return Map<String, dynamic>.from(json.decode(userStr));
      } catch (e) {
        print('Error parsing user: $e');
        return <String, dynamic>{};
      }
    }).where((user) => user.isNotEmpty).toList();
  }

  static Future<void> _saveRegisteredUsers(List<Map<String, dynamic>> users) async {
    final usersJson = users.map((user) => json.encode(user)).toList();
    await SharedPrefsHelper.saveStringList(_usersKey, usersJson);
  }

  static Future<void> _setCurrentUser(Map<String, dynamic> user) async {
    await SharedPrefsHelper.saveBool(_isLoggedInKey, true);
    await SharedPrefsHelper.saveString(_userKey, json.encode(user));
  }

  // Utility methods for debugging (remove in production)
  static Future<void> clearAllUsers() async {
    await SharedPrefsHelper.removeKey(_usersKey);
    await logout();
  }

  static List<Map<String, dynamic>> getAllUsers() {
    return _getRegisteredUsers();
  }
}