import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/auth_models.dart';

class AuthStorageService {
  static const _storage = FlutterSecureStorage();
  
  // Keys for secure storage
  static const String _authDataKey = 'auth_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _userPasswordKey = 'user_password';

  // Save authentication data
  Future<void> saveAuthData(AuthResponse authData) async {
    try {
      await _storage.write(key: _authDataKey, value: json.encode(authData.toJson()));
      await _storage.write(key: _isLoggedInKey, value: 'true');
    } catch (e) {
      throw Exception('Failed to save authentication data: $e');
    }
  }

  // Save user credentials for auto-login
  Future<void> saveUserCredentials(String email, String password) async {
    try {
      await _storage.write(key: _userEmailKey, value: email);
      await _storage.write(key: _userPasswordKey, value: password);
    } catch (e) {
      throw Exception('Failed to save user credentials: $e');
    }
  }

  // Get saved authentication data
  Future<AuthResponse?> getAuthData() async {
    try {
      final authDataString = await _storage.read(key: _authDataKey);
      if (authDataString != null) {
        final Map<String, dynamic> authDataJson = json.decode(authDataString);
        return AuthResponse.fromJson(authDataJson);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final isLoggedIn = await _storage.read(key: _isLoggedInKey);
      return isLoggedIn == 'true';
    } catch (e) {
      return false;
    }
  }

  // Get saved user credentials
  Future<Map<String, String>?> getUserCredentials() async {
    try {
      final email = await _storage.read(key: _userEmailKey);
      final password = await _storage.read(key: _userPasswordKey);
      
      if (email != null && password != null) {
        return {'email': email, 'password': password};
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear all authentication data
  Future<void> clearAuthData() async {
    try {
      await _storage.delete(key: _authDataKey);
      await _storage.delete(key: _isLoggedInKey);
      await _storage.delete(key: _userEmailKey);
      await _storage.delete(key: _userPasswordKey);
    } catch (e) {
      throw Exception('Failed to clear authentication data: $e');
    }
  }

  // Clear only credentials (keep auth data for current session)
  Future<void> clearCredentials() async {
    try {
      await _storage.delete(key: _userEmailKey);
      await _storage.delete(key: _userPasswordKey);
    } catch (e) {
      throw Exception('Failed to clear credentials: $e');
    }
  }
}