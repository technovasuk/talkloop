import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:siprix_voip_sdk/calls_model.dart';
import '../presentation/bloc/call_session_bloc.dart';
import '../presentation/bloc/call_session_event.dart';
import '../domain/call_status.dart';
import '../infrastructure/call_history_service.dart';
import '../domain/call_history_entity.dart';
import '../../notifications/infrastructure/push_service.dart';
import 'call_navigation_service.dart';
import '../../../core/routing/app_router.dart';

class CallListenerService {
  static final _instance = CallListenerService._internal();
  factory CallListenerService() => _instance;
  CallListenerService._internal();

  CallsModel? _callsModel;
  WidgetRef? _ref;
  GlobalKey<NavigatorState>? _navigatorKey;
  final PushService _pushService = PushService();
  final CallNavigationService _navigationService = CallNavigationService();
  bool _isListening = false;
  int? _lastCallId;

  void initialize({
    required CallsModel callsModel,
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    _callsModel = callsModel;
    _ref = ref;
    _navigatorKey = navigatorKey;
    
    // Initialize navigation service
    _navigationService.initialize(
      navigatorKey: navigatorKey,
      router: appRouter,
    );
    
    _startListening();
  }

  void _startListening() {
    if (_isListening || _callsModel == null) return;
    
    _isListening = true;
    _callsModel!.addListener(_onCallsChanged);
    print('📞 CallListenerService: Started listening for incoming calls');
  }

  void _onCallsChanged() {
    if (_callsModel == null) return;

    try {
      // Get the current switched call
      final switchedCall = _callsModel!.switchedCall();
      
      if (switchedCall != null) {
        final callId = switchedCall.myCallId;
        
        // Check if this is a new call (incoming or outgoing)
        if (callId != _lastCallId) {
          _lastCallId = callId;
          
          // Quick check for incoming call - optimize performance
          if (_isIncomingCall(switchedCall)) {
            print('📞 Incoming call detected: $callId');
            _handleNewCall(switchedCall);
          } else {
            print('📞 Outgoing call detected: $callId (ignoring)');
          }
        }
      } else if (_lastCallId != null) {
        // Call ended
        _lastCallId = null;
        _handleCallEnded();
      }
    } catch (e) {
      print('❌ CallListenerService error: $e');
    }
  }

  bool _isIncomingCall(dynamic switchedCall) {
    try {
      // Optimized incoming call detection
      // For Siprix SDK, we can check if the call has a 'from' field with SIP URI
      // This is more reliable than checking state/direction properties
      
      String? fromField;
      
      if (switchedCall is Map) {
        fromField = switchedCall['from'] as String?;
      } else {
        try {
          fromField = switchedCall.from as String?;
        } catch (e) {
          // Property access failed, continue with other checks
        }
      }
      
      // If we have a 'from' field with SIP URI, it's likely an incoming call
      if (fromField != null && fromField.isNotEmpty) {
        // Check if it contains SIP URI format (incoming calls typically have this)
        if (fromField.contains('<sip:') || fromField.contains('sip:')) {
          return true;
        }
      }
      
      // Fallback: check for direction/state properties (less reliable)
      if (switchedCall is Map) {
        final direction = switchedCall['direction'] ?? switchedCall['isIncoming'];
        if (direction == true || direction == 'incoming' || direction == 'INCOMING') {
          return true;
        }
      } else {
        try {
          final direction = switchedCall.direction ?? switchedCall.isIncoming;
          if (direction == true || direction == 'incoming' || direction == 'INCOMING') {
            return true;
          }
        } catch (e) {
          // Property access failed, continue
        }
      }
      
      // Default to incoming if we can't determine (conservative approach)
      return true;
      
    } catch (e) {
      print('❌ Error checking if call is incoming: $e');
      return true; // Default to incoming if we can't determine
    }
  }

  Future<void> _handleNewCall(dynamic switchedCall) async {
    // Handle both Map and object cases
    final callId = switchedCall is Map 
        ? switchedCall['myCallId'] as int
        : switchedCall.myCallId;


    // Try to extract caller information from the switchedCall object
    String from = 'Unknown Caller';
    try {
      // Get the raw from field first
      String rawFrom = 'Unknown Caller';
      
      if (switchedCall is Map) {
        rawFrom = switchedCall['from'] ?? 
                  switchedCall['remoteUri'] ?? 
                  switchedCall['caller'] ?? 
                  switchedCall['callerId'] ?? 
                  switchedCall['remoteParty'] ?? 
                  switchedCall['remoteNumber'] ?? 
                  switchedCall['fromNumber'] ?? 
                  'Unknown Caller';
      } else {
        // Try to access CallModel properties directly
        try {
          rawFrom = switchedCall.from ?? 
                     switchedCall.remoteUri ?? 
                     switchedCall.caller ?? 
                     switchedCall.callerId ?? 
                     switchedCall.remoteParty ?? 
                     switchedCall.remoteNumber ?? 
                     switchedCall.fromNumber ?? 
                     'Unknown Caller';
        } catch (e) {
          print('❌ Could not access CallModel properties: $e');
          rawFrom = 'Unknown Caller';
        }
      }

      if (rawFrom == 'Unknown Caller') {
        // Try to get remoteExt from either Map or CallModel object
        if (switchedCall is Map) {
          from = switchedCall['remoteExt'] ?? 'Unknown Caller';
        } else {
          from = switchedCall.remoteExt ?? 'Unknown Caller';
        }
      }else{
        // Extract caller number from the from field
        from = _extractCallerNumber(rawFrom);
      }
      
      print('📞 Raw from field: $rawFrom');
      print('📞 Extracted caller: $from');
      
    } catch (e) {
      print('❌ Error extracting caller information: $e');
      from = 'Unknown Caller';
    }
    
    print('📞 New call detected: $from (ID: $callId)');
    
    // Create call history entry for incoming call
    await _createIncomingCallHistory(callId, from);
    
    // Check if app is in foreground
    if (_isAppInForeground()) {
      _navigateToIncomingCallPage(callId, from);
    } else {
      _showIncomingCallNotification(callId, from);
    }
  }

  Future<void> _createIncomingCallHistory(int callId, String from) async {
    try {
      final callHistoryService = CallHistoryService();
      final callHistory = CallHistoryEntity(
        id: callId.toString(),
        phoneNumber: from,
        status: CallStatus.ringing,
        startTime: DateTime.now(),
        isIncoming: true,
      );
      
      await callHistoryService.addCallHistory(callHistory);
      print('📞 Created incoming call history for: $from');
    } catch (e) {
      print('❌ Failed to create call history: $e');
    }
  }

  bool _isAppInForeground() {
    // Check if the app is in foreground by checking if navigator is available
    return _navigatorKey?.currentState != null;
  }

  void _navigateToIncomingCallPage(int callId, String from) {
    try {
      if (_isAppInForeground()) {
        // App is in foreground, navigate directly
        _navigationService.navigateToIncomingCall(
          from: from,
          callId: callId,
        );
        print('📞 Navigated to incoming call page: $from');
      } else {
        // App is in background, show notification
        _showIncomingCallNotification(callId, from);
        print('📞 Showing notification for incoming call: $from');
      }
    } catch (e) {
      print('❌ Failed to handle incoming call: $e');
      // Fallback to notification
      _showIncomingCallNotification(callId, from);
    }
  }

  Future<void> _showIncomingCallNotification(int callId, String from) async {
    try {
      await _pushService.showIncomingCall(
        from: from,
        callId: callId,
      );
      print('📞 Showed incoming call notification for: $from');
    } catch (e) {
      print('❌ Failed to show incoming call notification: $e');
    }
  }

  void _handleCallEnded() {
    print('📞 Call ended');
    // Could add cleanup logic here if needed
  }

  void dispose() {
    if (_isListening && _callsModel != null) {
      _callsModel!.removeListener(_onCallsChanged);
      _isListening = false;
      print('📞 CallListenerService: Stopped listening');
    }
  }

  // Method to manually trigger incoming call for testing
  void triggerTestIncomingCall() {
    print('📞 Triggering test incoming call');
    _handleNewCall({
      'myCallId': 12345,
      'from': '+1234567890',
    });
  }

  // Method to test notification directly
  void triggerTestNotification() {
    print('📞 Triggering test notification');
    _showIncomingCallNotification(12345, '+1234567890');
  }

  // Method to test caller number extraction with different formats
  void testCallerExtraction() {
    print('📞 Testing caller number extraction...');
    
    final testCases = [
      '"Atif - 4005" <sip:4005@192.168.174.146>',
      '"John Doe" <sip:1234@192.168.1.100>',
      'sip:5678@192.168.1.200',
      'tel:+1234567890',
      '9876@192.168.1.50',
      '+1234567890',
      '1234',
      'Unknown Caller',
    ];
    
    for (final testCase in testCases) {
      final extracted = _extractCallerNumber(testCase);
      print('📞 Input: "$testCase" -> Extracted: "$extracted"');
    }
  }

  /// Extract caller number from various SIP URI formats
  String _extractCallerNumber(String rawFrom) {
    if (rawFrom == 'Unknown Caller' || rawFrom.isEmpty) {
      return 'Unknown Caller';
    }
    
    try {
      // Handle format: "Display Name" <sip:number@domain>
      // Example: "Atif - 4005" <sip:4005@192.168.174.146>
      final sipUriMatch = RegExp(r'<sip:([^@>]+)@').firstMatch(rawFrom);
      if (sipUriMatch != null) {
        final number = sipUriMatch.group(1);
        if (number != null && number.isNotEmpty) {
          return number;
        }
      }
      
      // Handle format: sip:number@domain
      // Example: sip:4005@192.168.174.146
      final directSipMatch = RegExp(r'sip:([^@]+)@').firstMatch(rawFrom);
      if (directSipMatch != null) {
        final number = directSipMatch.group(1);
        if (number != null && number.isNotEmpty) {
          return number;
        }
      }
      
      // Handle format: tel:number
      // Example: tel:+1234567890
      final telMatch = RegExp(r'tel:([^>]+)').firstMatch(rawFrom);
      if (telMatch != null) {
        final number = telMatch.group(1);
        if (number != null && number.isNotEmpty) {
          return number;
        }
      }
      
      // Handle format: number@domain
      // Example: 4005@192.168.174.146
      final emailMatch = RegExp(r'^([^@]+)@').firstMatch(rawFrom);
      if (emailMatch != null) {
        final number = emailMatch.group(1);
        if (number != null && number.isNotEmpty) {
          return number;
        }
      }
      
      // If it's just a plain number, return it
      if (RegExp(r'^[\+]?[0-9\-\s\(\)]+$').hasMatch(rawFrom)) {
        return rawFrom;
      }
      
      // Try to extract any number from the string
      final numberMatch = RegExp(r'(\d+)').firstMatch(rawFrom);
      if (numberMatch != null) {
        return numberMatch.group(1) ?? 'Unknown Caller';
      }
      
      // If all else fails, return the raw string (might contain useful info)
      return rawFrom;
      
    } catch (e) {
      print('❌ Error extracting caller number from: $rawFrom - $e');
      return 'Unknown Caller';
    }
  }
}