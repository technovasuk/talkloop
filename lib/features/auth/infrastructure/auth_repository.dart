import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/auth_models.dart';
import 'auth_api_service.dart';
import 'auth_storage_service.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final AuthStorageService _storageService;

  AuthRepository({
    required AuthApiService apiService,
    required AuthStorageService storageService,
  }) : _apiService = apiService, _storageService = storageService;

  // Sign in with email and password
  Future<AuthResponse> signIn(String email, String password, String fcmToken) async {
    try {
      final request = AuthRequest(
        email: email,
        password: password,
        fcmToken: fcmToken,
      );

      final response = await _apiService.signIn(request);
      
      // Save auth data and credentials for auto-login
      await _storageService.saveAuthData(response);
      await _storageService.saveUserCredentials(email, password);
      
      return response;
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  // Send OTP to phone number
  Future<void> sendOtp(String phoneNumber, String countryCode, String fcmToken) async {
    try {
      final request = PhoneAuthRequest(
        phoneNumber: phoneNumber,
        countryCode: countryCode,
        fcmToken: fcmToken,
      );

      await _apiService.sendOtp(request);
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  // Verify OTP and sign in
  Future<AuthResponse> verifyOtp(String phoneNumber, String countryCode, String otp, String fcmToken) async {
    try {
      final request = OtpVerificationRequest(
        phoneNumber: phoneNumber,
        countryCode: countryCode,
        otp: otp,
        fcmToken: fcmToken,
      );

      final response = await _apiService.verifyOtp(request);
      
      // Save auth data for phone authentication
      await _storageService.saveAuthData(response);
      
      return response;
    } catch (e) {
      throw Exception('OTP verification failed: $e');
    }
  }

  // Auto sign in with saved credentials
  Future<AuthResponse?> autoSignIn(String fcmToken) async {
    try {
      final credentials = await _storageService.getUserCredentials();
      if (credentials == null) {
        return null;
      }

      final request = AuthRequest(
        email: credentials['email']!,
        password: credentials['password']!,
        fcmToken: fcmToken,
      );

      final response = await _apiService.signIn(request);
      await _storageService.saveAuthData(response);
      
      return response;
    } catch (e) {
      // If auto sign in fails, clear saved credentials
      await _storageService.clearCredentials();
      return null;
    }
  }

  // Get current auth data
  Future<AuthResponse?> getCurrentAuthData() async {
    return await _storageService.getAuthData();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _storageService.isLoggedIn();
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _apiService.signOut();
      await _storageService.clearAuthData();
    } catch (e) {
      // Even if API call fails, clear local data
      await _storageService.clearAuthData();
    }
  }

  // Get saved credentials
  Future<Map<String, String>?> getSavedCredentials() async {
    return await _storageService.getUserCredentials();
  }

  // Sign in with Firebase (Google/Microsoft)
  Future<AuthResponse> signInWithFirebase(String idToken, String fcmToken) async {
    try {
      final request = FirebaseLoginRequest(
        idToken: idToken,
        fcmToken: fcmToken,
      );

      final response = await _apiService.firebaseLogin(request);
      
      // Save auth data for Firebase authentication
      await _storageService.saveAuthData(response);
      
      return response;
    } catch (e) {
      throw Exception('Firebase sign in failed: $e');
    }
  }
}

// Providers
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  return AuthApiService();
});

final authStorageServiceProvider = Provider<AuthStorageService>((ref) {
  return AuthStorageService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiService: ref.read(authApiServiceProvider),
    storageService: ref.read(authStorageServiceProvider),
  );
});
