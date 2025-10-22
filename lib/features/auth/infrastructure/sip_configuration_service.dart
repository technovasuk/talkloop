import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../call/infrastructure/siprix_adapter.dart';
import '../domain/auth_models.dart';

class SipConfigurationService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Configure SIP account after successful authentication
  Future<void> configureSipAccount(WidgetRef ref, AuthResponse authData) async {
    try {
      // Store SIP credentials securely
      await _storage.write(key: 'sip_server', value: authData.sipServer.serverUrl);
      await _storage.write(key: 'sip_extension', value: authData.extensionId.toString());
      await _storage.write(key: 'sip_password', value: authData.secret);
      await _storage.write(key: 'sip_transport', value: 'TLS'); // Default to TLS for security

      // Add account to Siprix
      await addSipAccount(
        ref,
        server: authData.sipServer.serverUrl,
        extension: authData.extensionId.toString(),
        password: authData.secret,
        transport: 'TLS',
      );

      print('✅ SIP account configured successfully');
      print('📞 Server: ${authData.sipServer.serverUrl}');
      print('📞 Extension: ${authData.extensionId}');
      print('📞 User: ${authData.user.name} (${authData.user.email})');
    } catch (e) {
      print('❌ Failed to configure SIP account: $e');
      throw Exception('Failed to configure SIP account: $e');
    }
  }// Configure SIP account after successful authentication
  Future<void> AddSipAccount(WidgetRef ref, AuthResponse authData) async {
    try {

      // Add account to Siprix
      await addSipAccount(
        ref,
        server: authData.sipServer.serverUrl,
        extension: authData.extensionId.toString(),
        password: authData.secret,
        transport: 'TLS',
      );

      print('✅ SIP account configured successfully');
      print('📞 Server: ${authData.sipServer.serverUrl}');
      print('📞 Extension: ${authData.extensionId}');
      print('📞 User: ${authData.user.name} (${authData.user.email})');
    } catch (e) {
      print('❌ Failed to configure SIP account: $e');
      throw Exception('Failed to configure SIP account: $e');
    }
  }

  // Get current SIP configuration
  Future<Map<String, String>?> getCurrentSipConfig() async {
    try {
      final server = await _storage.read(key: 'sip_server');
      final extension = await _storage.read(key: 'sip_extension');
      final password = await _storage.read(key: 'sip_password');
      final transport = await _storage.read(key: 'sip_transport');

      if (server != null && extension != null && password != null) {
        return {
          'server': server,
          'extension': extension,
          'password': password,
          'transport': transport ?? 'TLS',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear SIP configuration
  Future<void> clearSipConfig() async {
    try {
      await _storage.delete(key: 'sip_server');
      await _storage.delete(key: 'sip_extension');
      await _storage.delete(key: 'sip_password');
      await _storage.delete(key: 'sip_transport');
    } catch (e) {
      print('❌ Failed to clear SIP configuration: $e');
    }
  }
}

// Provider
final sipConfigurationServiceProvider = Provider<SipConfigurationService>((ref) {
  return SipConfigurationService();
});

