import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsService {
  static final _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  Future<void> initialize() async {
    // Set up Crashlytics
    await _crashlytics.setCrashlyticsCollectionEnabled(true);
  }

  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
    await _crashlytics.setUserIdentifier(userId);
  }

  // Auth events
  Future<void> logAuthLoginSuccess(String method) async {
    await _analytics.logEvent(
      name: 'auth_login_success',
      parameters: {'method': method},
    );
  }

  Future<void> logAuthLoginFail(String method, String error) async {
    await _analytics.logEvent(
      name: 'auth_login_fail',
      parameters: {'method': method, 'error': error},
    );
  }

  // SIP events
  Future<void> logSipRegisterOk() async {
    await _analytics.logEvent(name: 'sip_register_ok');
  }

  Future<void> logSipRegisterFail(String error) async {
    await _analytics.logEvent(
      name: 'sip_register_fail',
      parameters: {'error': error},
    );
  }

  // Call events
  Future<void> logCallOutgoingStart(String to) async {
    await _analytics.logEvent(
      name: 'call_outgoing_start',
      parameters: {'to': to},
    );
  }

  Future<void> logCallIncomingShow(String from) async {
    await _analytics.logEvent(
      name: 'call_incoming_show',
      parameters: {'from': from},
    );
  }

  Future<void> logCallAnswer() async {
    await _analytics.logEvent(name: 'call_answer');
  }

  Future<void> logCallConnected() async {
    await _analytics.logEvent(name: 'call_connected');
  }

  Future<void> logCallHold() async {
    await _analytics.logEvent(name: 'call_hold');
  }

  Future<void> logCallResume() async {
    await _analytics.logEvent(name: 'call_resume');
  }

  Future<void> logCallMute() async {
    await _analytics.logEvent(name: 'call_mute');
  }

  Future<void> logCallUnmute() async {
    await _analytics.logEvent(name: 'call_unmute');
  }

  Future<void> logCallEnd() async {
    await _analytics.logEvent(name: 'call_end');
  }

  Future<void> logCallFail(String error) async {
    await _analytics.logEvent(
      name: 'call_fail',
      parameters: {'error': error},
    );
  }

  // Dialer events
  Future<void> logDialerStart() async {
    await _analytics.logEvent(name: 'dialer_start');
  }

  Future<void> logDialerPause() async {
    await _analytics.logEvent(name: 'dialer_pause');
  }

  Future<void> logDialerNextLead() async {
    await _analytics.logEvent(name: 'dialer_next_lead');
  }

  Future<void> logDialerWrapSubmit() async {
    await _analytics.logEvent(name: 'dialer_wrap_submit');
  }

  Future<void> logRecallScheduled() async {
    await _analytics.logEvent(name: 'recall_scheduled');
  }

  Future<void> logRecallTriggered() async {
    await _analytics.logEvent(name: 'recall_triggered');
  }

  // Test crash for development
  void testCrash() {
    _crashlytics.crash();
  }

  // Log non-fatal error
  Future<void> logError(dynamic error, StackTrace? stackTrace) async {
    await _crashlytics.recordError(error, stackTrace);
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});
