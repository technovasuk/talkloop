import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../domain/auth_models.dart';

class AuthApiService {
  static const String _baseUrl = 'https://99text.com/gateway';
  static const String _apiPrefix = '/sip/server/extension';
  static const String login_url = '$_baseUrl$_apiPrefix/login';
  static const String send_otp_url = '$_baseUrl$_apiPrefix/send-otp';
  static const String verify_otp_url = '$_baseUrl$_apiPrefix/verify-otp';
  static const String firebase_login_url = '$_baseUrl$_apiPrefix/firebase-login';

  Future<AuthResponse> signIn(AuthRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$login_url'),
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(request.toJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200||response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return AuthResponse.fromJson(data);
      } else {
        // Handle different error status codes
        String errorMessage = 'Authentication failed';
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
          // If response body is not JSON, use status code message
          switch (response.statusCode) {
            case 401:
              errorMessage = 'Invalid email or password';
              break;
            case 403:
              errorMessage = 'Account access denied';
              break;
            case 404:
              errorMessage = 'User not found';
              break;
            case 500:
              errorMessage = 'Server error. Please try again later';
              break;
            default:
              errorMessage = 'Authentication failed (${response.statusCode})';
          }
        }
        throw Exception(errorMessage);
      }
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('HTTP error occurred');
    } on FormatException {
      throw Exception('Invalid response format');
    } on TimeoutException {
      throw Exception('Request timeout. Please check your internet connection.');
    } catch (e) {
      throw Exception('Authentication failed: $e');
    }
  }

  Future<void> sendOtp(PhoneAuthRequest request) async {
    try {
      final response = await http.post(
        Uri.parse(send_otp_url),
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(request.toJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // OTP sent successfully
        return;
      } else {
        String errorMessage = 'Failed to send OTP';
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
          switch (response.statusCode) {
            case 400:
              errorMessage = 'Invalid phone number';
              break;
            case 429:
              errorMessage = 'Too many requests. Please try again later';
              break;
            case 500:
              errorMessage = 'Server error. Please try again later';
              break;
            default:
              errorMessage = 'Failed to send OTP (${response.statusCode})';
          }
        }
        throw Exception(errorMessage);
      }
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('HTTP error occurred');
    } on FormatException {
      throw Exception('Invalid response format');
    } on TimeoutException {
      throw Exception('Request timeout. Please check your internet connection.');
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  Future<AuthResponse> verifyOtp(OtpVerificationRequest request) async {
    try {
      final response = await http.post(
        Uri.parse(verify_otp_url),
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(request.toJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return AuthResponse.fromJson(data);
      } else {
        String errorMessage = 'OTP verification failed';
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
          switch (response.statusCode) {
            case 400:
              errorMessage = 'Invalid OTP code';
              break;
            case 401:
              errorMessage = 'OTP expired or invalid';
              break;
            case 404:
              errorMessage = 'Phone number not found';
              break;
            case 500:
              errorMessage = 'Server error. Please try again later';
              break;
            default:
              errorMessage = 'OTP verification failed (${response.statusCode})';
          }
        }
        throw Exception(errorMessage);
      }
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('HTTP error occurred');
    } on FormatException {
      throw Exception('Invalid response format');
    } on TimeoutException {
      throw Exception('Request timeout. Please check your internet connection.');
    } catch (e) {
      throw Exception('OTP verification failed: $e');
    }
  }

  Future<AuthResponse> firebaseLogin(FirebaseLoginRequest request) async {
    try {
      final response = await http.post(
        Uri.parse(firebase_login_url),
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(request.toJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return AuthResponse.fromJson(data);
      } else {
        // Handle different error status codes
        String errorMessage = 'Firebase authentication failed';
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
          // If response body is not JSON, use status code message
          switch (response.statusCode) {
            case 401:
              errorMessage = 'Invalid Firebase token';
              break;
            case 403:
              errorMessage = 'Firebase authentication denied';
              break;
            case 404:
              errorMessage = 'User not found';
              break;
            case 500:
              errorMessage = 'Server error. Please try again later';
              break;
            default:
              errorMessage = 'Firebase authentication failed (${response.statusCode})';
          }
        }
        throw Exception(errorMessage);
      }
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('HTTP error occurred');
    } on FormatException {
      throw Exception('Invalid response format');
    } on TimeoutException {
      throw Exception('Request timeout. Please check your internet connection.');
    } catch (e) {
      throw Exception('Firebase authentication failed: $e');
    }
  }

  Future<void> signOut() async {
    // Implement sign out API call if needed
    // For now, we'll just clear local storage
  }
}
