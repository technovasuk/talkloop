import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siprix_voip_sdk/siprix_voip_sdk.dart';
import 'package:siprix_voip_sdk/accounts_model.dart';
import 'package:siprix_voip_sdk/calls_model.dart';
import 'package:siprix_voip_sdk/logs_model.dart';
import 'package:siprix_voip_sdk/network_model.dart';

final siprixSdkProvider = Provider<SiprixVoipSdk>((ref) => SiprixVoipSdk());
final logsModelProvider = Provider<LogsModel>((ref) {
  return LogsModel(true);
});

final accountsModelProvider = ChangeNotifierProvider<AccountsModel>((ref) => AccountsModel());
final callsModelProvider    = ChangeNotifierProvider<CallsModel>((ref) {
  final a = ref.read(accountsModelProvider);
  return CallsModel(a);
});

final siprixInitProvider = Provider<Future<void>>((ref) async {
  final sdk  = ref.read(siprixSdkProvider);
  final logs = ref.read(logsModelProvider);

  final init = InitData()
    ..license = const String.fromEnvironment('SIPRIX_LICENSE', defaultValue: '...trial...')
    ..logLevelFile = LogLevel.info
    ..enableCallKit = true   // iOS
    ..enablePushKit = true;  // iOS

  await sdk.initialize(init, logs);
});

// Add SIP account (securely stored)
Future<void> addSipAccount(WidgetRef ref, {
  required String server,
  required String extension,
  required String password,
  int expire = 300,
  String transport = 'TLS', // Default to TLS for security
}) async {
  final accounts = ref.read(accountsModelProvider);
  final acc = AccountModel()
    ..sipServer = server
    ..sipExtension = extension
    ..sipPassword = password
    ..expireTime = expire
    ..transport = transport == 'TLS' ? SipTransport.tls : (transport == 'TCP' ? SipTransport.tcp : SipTransport.udp);
  await accounts.addAccount(acc);
}
