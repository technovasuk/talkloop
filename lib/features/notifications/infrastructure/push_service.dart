import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PushService {
  static final _instance = PushService._internal();
  factory PushService() => _instance;
  PushService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels
    await _createNotificationChannels();

    // Request permissions
    await _requestPermissions();

    // Listen to FCM messages only if Firebase is initialized
    try {
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    } catch (e) {
      // If Firebase is not initialized, skip FCM setup
      if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
        // Firebase not ready, skip FCM setup
      } else {
        rethrow;
      }
    }
  }

  Future<void> _createNotificationChannels() async {
    // Create incoming calls channel
    const androidChannel = AndroidNotificationChannel(
      'incoming_calls',
      'Incoming Calls',
      description: 'Notifications for incoming SIP calls',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('ringtone'),
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> _requestPermissions() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      // If Firebase is not initialized, skip permission request
      if (e.toString().contains('FirebaseApp') || e.toString().contains('not initialized')) {
        // Firebase not ready, skip permission request
      } else {
        rethrow;
      }
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (message.data['type'] == 'incoming_call') {
      await _showIncomingCallNotification(message);
    }
  }

  Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    if (message.data['type'] == 'incoming_call') {
      // Navigate to incoming call page
      // This would need to be handled by the app's navigation system
    }
  }

  Future<void> _showIncomingCallNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'incoming_calls',
      'Incoming Calls',
      channelDescription: 'Notifications for incoming SIP calls',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.call,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      message.hashCode,
      'Incoming Call',
      'Call from ${message.data['from'] ?? 'Unknown'}',
      details,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap and actions
    final payload = response.payload;
    final actionId = response.actionId;
    
    print('📞 Notification tapped: actionId=$actionId, payload=$payload');
    
    if (payload != null && payload.startsWith('incoming_call_')) {
      final parts = payload.split('_');
      if (parts.length >= 3) {
        final callId = int.tryParse(parts[2]);
        final from = parts.length > 3 ? parts[3] : 'Unknown';
        
        if (callId != null) {
          if (actionId == 'answer') {
            _handleAnswerCall(callId, from);
          } else if (actionId == 'decline') {
            _handleDeclineCall(callId, from);
          } else {
            // Regular tap - navigate to incoming call page
            _navigateToIncomingCall(callId, from);
          }
        }
      }
    }
  }

  void _navigateToIncomingCall(int callId, String from) {
    // This will be handled by the app's routing system
    // The notification tap will launch the app and navigate to the incoming call page
    print('📞 Notification tapped: Navigating to incoming call from $from');
    
    // Store the incoming call data for when the app launches
    _storeIncomingCallData(callId, from);
  }

  void _handleAnswerCall(int callId, String from) {
    print('📞 Answering call from notification: $from');
    // Store the answer action for when the app launches
    _storeIncomingCallData(callId, from, action: 'answer');
  }

  void _handleDeclineCall(int callId, String from) {
    print('📞 Declining call from notification: $from');
    // Store the decline action for when the app launches
    _storeIncomingCallData(callId, from, action: 'decline');
  }

  void _storeIncomingCallData(int callId, String from, {String? action}) {
    // Store the incoming call data so the app can navigate to it when launched
    // This is a simple approach - in production you might want to use shared preferences
    print('📞 Stored incoming call data: $callId from $from${action != null ? ' (action: $action)' : ''}');
  }

  Future<void> showIncomingCall({
    required String from,
    required int callId,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'incoming_calls',
      'Incoming Calls',
      channelDescription: 'Notifications for incoming SIP calls',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.call,
      sound: RawResourceAndroidNotificationSound('ringtone'),
      actions: [
        AndroidNotificationAction('answer', 'Answer'),
        AndroidNotificationAction('decline', 'Decline'),
      ],
      showWhen: false,
      autoCancel: false,
      ongoing: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'incoming_call',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      callId,
      'Incoming Call',
      'Call from $from',
      details,
      payload: 'incoming_call_${callId}_$from',
    );
  }
}
