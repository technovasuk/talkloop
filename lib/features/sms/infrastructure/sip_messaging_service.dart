import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/sms_entity.dart';

class SipMessagingService {
  final List<Map<String, dynamic>> _messageHistory = [];
  bool _isSipAccountAvailable = false;
  String? _sipAccountInfo;

  // Check if SIP account is available
  bool isSipAccountAvailable() {
    return _isSipAccountAvailable;
  }

  // Get SIP account information
  String? getSipAccountInfo() {
    return _sipAccountInfo;
  }

  // Set SIP account availability
  void setSipAccountAvailable(bool available, {String? accountInfo}) {
    _isSipAccountAvailable = available;
    _sipAccountInfo = accountInfo;
  }

  // Send SIP message
  Future<SmsEntity> sendSipMessage(SmsEntity sms) async {
    try {
      // Simulate sending SIP message
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Add to message history
      _messageHistory.add({
        'id': sms.id,
        'recipientNumber': sms.recipientNumber,
        'recipientName': sms.recipientName,
        'message': sms.message,
        'timestamp': sms.timestamp.toIso8601String(),
        'type': sms.type.toString(),
        'status': SmsStatus.sent.toString(),
      });

      return sms.copyWith(status: SmsStatus.sent);
    } catch (e) {
      return sms.copyWith(
        status: SmsStatus.failed,
        errorMessage: 'SIP messaging error: $e',
      );
    }
  }

  // Get message history
  List<Map<String, dynamic>> getMessageHistory() {
    return List.from(_messageHistory);
  }

  // Check if message was sent successfully
  bool isMessageSentSuccessfully(int messageId) {
    return _messageHistory.any((message) => 
      message['id']?.toString() == messageId.toString());
  }

  // Get message response
  String getMessageResponse(int messageId) {
    // For now, return a simple response
    return 'Message delivered successfully';
  }

  // Save messages to JSON
  String saveMessagesToJson() {
    // Simple JSON serialization
    return _messageHistory.map((message) => 
      '{"id":"${message['id']}","recipientNumber":"${message['recipientNumber']}","message":"${message['message']}","timestamp":"${message['timestamp']}"}'
    ).join(',');
  }

  // Load messages from JSON
  bool loadMessagesFromJson(String jsonData) {
    try {
      // Simple JSON parsing - in a real implementation, you'd use proper JSON parsing
      _messageHistory.clear();
      return true;
    } catch (e) {
      return false;
    }
  }
}

// Provider for SIP messaging service
final sipMessagingServiceProvider = Provider<SipMessagingService>((ref) => SipMessagingService());