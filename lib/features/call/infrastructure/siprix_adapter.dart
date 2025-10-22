import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siprix_voip_sdk/messages_model.dart';
import 'package:siprix_voip_sdk/siprix_voip_sdk.dart';
import 'package:siprix_voip_sdk/accounts_model.dart';
import 'package:siprix_voip_sdk/calls_model.dart';
import 'package:siprix_voip_sdk/logs_model.dart';
import 'package:siprix_voip_sdk/network_model.dart';

import '../../../core/config/env.dart';
import '../../../core/routing/app_router.dart';
import 'call_listener_service.dart';
import 'call_navigation_service.dart';

// Global navigator key for navigation from background
final globalNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>((ref) {
  return globalNavigatorKey;
});

final siprixSdkProvider = Provider<SiprixVoipSdk>((ref) => SiprixVoipSdk());
final logsModelProvider = Provider<LogsModel>((ref) {
  return LogsModel(true);
});

final accountsModelProvider = ChangeNotifierProvider<AccountsModel>(
  (ref) => AccountsModel(),
);

final messageModelProvider = ChangeNotifierProvider<MessagesModel>(
      (ref) {
        final messagesModel = MessagesModel(ref.read(accountsModelProvider));
        
        // Set up message persistence callback
        messagesModel.onSaveChanges = (String jsonStr) {
          // Save messages to persistent storage
          // This will be called automatically when messages change
          // You can implement your preferred storage method here
        };
        
        return messagesModel;
      },
);
final callsModelProvider = ChangeNotifierProvider<CallsModel>((ref) {
  final a = ref.read(accountsModelProvider);
  return CallsModel(a);
});

final siprixInitProvider = Provider<Future<void>>((ref) async {
  final sdk = ref.read(siprixSdkProvider);
  final logs = ref.read(logsModelProvider);

  final init =
      InitData()
        ..license = const String.fromEnvironment(
          'SIPRIX_LICENSE',
          defaultValue: Env.siprixLicense,
        )
        ..logLevelFile = LogLevel.info
        ..enableCallKit =
            true // iOS
        ..enablePushKit = true; // iOS

  await sdk.initialize(init, logs);
  
  print('📞 Siprix SDK initialized');
});

// Add SIP account (securely stored)
Future<void> addSipAccount(
  WidgetRef ref, {
  required String server,
  required String extension,
  required String password,
  int expire = 300,
  String transport = 'TLS', // Default to TLS for security
}) async {
  final accounts = ref.read(accountsModelProvider);
  final acc =
      AccountModel()
        ..sipServer = server
        ..sipExtension = extension
        ..sipPassword = password
        ..expireTime = expire
        ..transport =
            transport == 'TLS'
                ? SipTransport.tls
                : (transport == 'TCP' ? SipTransport.tcp : SipTransport.udp);

  // Force use of sip:// scheme instead of sips:// for TLS transport
  if (transport == 'TLS') {
    acc.tlsUseSipScheme = true; // Use sip:// instead of sips:// for TLS
  }

  await accounts.addAccount(acc);
}
