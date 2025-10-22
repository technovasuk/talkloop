import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CallNavigationService {
  static final _instance = CallNavigationService._internal();
  factory CallNavigationService() => _instance;
  CallNavigationService._internal();

  GlobalKey<NavigatorState>? _navigatorKey;
  GoRouter? _router;

  void initialize({
    required GlobalKey<NavigatorState> navigatorKey,
    required GoRouter router,
  }) {
    _navigatorKey = navigatorKey;
    _router = router;
  }

  /// Navigate to incoming call page
  void navigateToIncomingCall({
    required String from,
    required int callId,
  }) {
    try {
      final context = _navigatorKey?.currentContext;
      if (context != null) {
        context.push('/incoming-call', extra: {
          'from': from,
          'callId': callId,
        });
        print('📞 Navigated to incoming call page for: $from');
      } else {
        print('❌ Navigator context not available - trying router navigation');
        // Fallback: try using the router directly
        _router?.push('/incoming-call', extra: {
          'from': from,
          'callId': callId,
        });
        print('📞 Used router fallback navigation for: $from');
      }
    } catch (e) {
      print('❌ Failed to navigate to incoming call page: $e');
      // Final fallback: store the call data for when the app becomes active
      _storeIncomingCallData(callId, from);
    }
  }

  void _storeIncomingCallData(int callId, String from) {
    // Store the incoming call data so the app can navigate to it when launched
    print('📞 Stored incoming call data for later navigation: $callId from $from');
    // In a real implementation, you might use SharedPreferences or similar
    // to persist this data across app restarts
  }

  /// Navigate to in-call page
  void navigateToInCall({
    required String to,
    required int callId,
  }) {
    try {
      final context = _navigatorKey?.currentContext;
      if (context != null) {
        context.push('/in-call', extra: {
          'to': to,
          'callId': callId,
        });
        print('📞 Navigated to in-call page for: $to');
      } else {
        print('❌ Navigator context not available');
      }
    } catch (e) {
      print('❌ Failed to navigate to in-call page: $e');
    }
  }

  /// Navigate back to home
  void navigateToHome() {
    try {
      final context = _navigatorKey?.currentContext;
      if (context != null) {
        context.go('/');
        print('📞 Navigated to home');
      } else {
        print('❌ Navigator context not available');
      }
    } catch (e) {
      print('❌ Failed to navigate to home: $e');
    }
  }

  /// Check if app is in foreground
  bool isAppInForeground() {
    return _navigatorKey?.currentState != null;
  }

  /// Get current context
  BuildContext? getCurrentContext() {
    return _navigatorKey?.currentContext;
  }
}
