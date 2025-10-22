import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../domain/auth_models.dart';
import '../infrastructure/auth_repository.dart';
import '../infrastructure/firebase_auth_repository.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final FirebaseAuthRepository _firebaseAuthRepository;

  AuthNotifier(
    this._authRepository,
    this._firebaseAuthRepository,
  ) : super(const AuthState());

  // Initialize auth state on app start
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        final authData = await _authRepository.getCurrentAuthData();
        if (authData != null) {
          state = state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            authData: authData,
          );
        } else {
          // Try auto sign in
          await _autoSignIn();
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Auto sign in with saved credentials
  Future<void> _autoSignIn() async {
    try {
      // Ensure Firebase is initialized before accessing FirebaseMessaging
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // If Firebase is not initialized, skip FCM token
        if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
          fcmToken = null;
        } else {
          rethrow;
        }
      }
      
      if (fcmToken != null) {
        final authData = await _authRepository.autoSignIn(fcmToken);
        if (authData != null) {
          state = state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            authData: authData,
          );
        } else {
          state = state.copyWith(isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Sign in with email and password
  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Ensure Firebase is initialized before accessing FirebaseMessaging
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // If Firebase is not initialized, skip FCM token
        if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
          fcmToken = null;
        } else {
          rethrow;
        }
      }
      
      if (fcmToken == null) {
        throw Exception('Failed to get FCM token');
      }

      final authData = await _authRepository.signIn(email, password, fcmToken);
      
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        authData: authData,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Sign in with Google
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final userCredential = await _firebaseAuthRepository.signInWithGoogle();
      final user = userCredential.user;
      
      if (user != null) {
        // Get FCM token
        String? fcmToken;
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
            fcmToken = null;
          } else {
            rethrow;
          }
        }
        
        if (fcmToken == null) {
          throw Exception('Failed to get FCM token');
        }

        // Get the ID token from Firebase Auth
        final idToken = await user.getIdToken();
        
        if (idToken == null || idToken.isEmpty) {
          throw Exception('Failed to get ID token from Firebase');
        }
        
        // Call the Firebase login API with actual ID token
        final authData = await _authRepository.signInWithFirebase(idToken, fcmToken);
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          authData: authData,
          error: null,
        );
      } else {
        throw Exception('Failed to get user information from Google');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Sign in with Microsoft
  Future<void> signInWithMicrosoft() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final userCredential = await _firebaseAuthRepository.signInWithMicrosoft();
      final user = userCredential.user;
      
      if (user != null) {
        // Get FCM token
        String? fcmToken;
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
            fcmToken = null;
          } else {
            rethrow;
          }
        }
        
        if (fcmToken == null) {
          throw Exception('Failed to get FCM token');
        }

        // Get the ID token from Firebase Auth
        final idToken = await user.getIdToken();
        
        if (idToken == null || idToken.isEmpty) {
          throw Exception('Failed to get ID token from Firebase');
        }
        
        // Call the Firebase login API
        final authData = await _authRepository.signInWithFirebase(idToken, fcmToken);
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          authData: authData,
          error: null,
        );
      } else {
        throw Exception('Failed to get user information from Microsoft');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Send OTP to phone number
  Future<void> sendOtp(String phoneNumber, String countryCode) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Ensure Firebase is initialized before accessing FirebaseMessaging
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // If Firebase is not initialized, skip FCM token
        if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
          fcmToken = null;
        } else {
          rethrow;
        }
      }
      
      if (fcmToken == null) {
        throw Exception('Failed to get FCM token');
      }

      await _authRepository.sendOtp(phoneNumber, countryCode, fcmToken);
      
      state = state.copyWith(
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Verify OTP and sign in
  Future<void> verifyOtp(String phoneNumber, String countryCode, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Ensure Firebase is initialized before accessing FirebaseMessaging
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // If Firebase is not initialized, skip FCM token
        if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
          fcmToken = null;
        } else {
          rethrow;
        }
      }
      
      if (fcmToken == null) {
        throw Exception('Failed to get FCM token');
      }

      final authData = await _authRepository.verifyOtp(phoneNumber, countryCode, otp, fcmToken);
      
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        authData: authData,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await _authRepository.signOut();
      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }


  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // Get current auth data
  AuthResponse? get currentAuthData => state.authData;
  
  // Check if user is authenticated
  bool get isAuthenticated => state.isAuthenticated;
  
  // Check if loading
  bool get isLoading => state.isLoading;
  
  // Get error message
  String? get error => state.error;
}

// Provider
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(authRepositoryProvider),
    ref.read(firebaseAuthRepositoryProvider),
  );
});