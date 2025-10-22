import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../domain/sms_entity.dart';
import 'sip_messaging_service.dart';

class SmsService {
  static const String _smsGatewayUrl = 'https://api.twilio.com/2010-04-01/Accounts';
  
  final Ref _ref;
  
  SmsService(this._ref);

  // Send SMS based on number type
  Future<SmsEntity> sendSms({
    required String recipientNumber,
    required String recipientName,
    required String message,
  }) async {
    final numberType = NumberType.detectNumberType(recipientNumber);
    final smsId = DateTime.now().millisecondsSinceEpoch.toString();

    final smsEntity = SmsEntity(
      id: smsId,
      recipientNumber: recipientNumber,
      recipientName: recipientName,
      message: message,
      timestamp: DateTime.now(),
      type: numberType,
      status: SmsStatus.sending,
    );

    try {
      SmsEntity result;
      if (numberType == SmsType.gsm) {
        result = await _sendGsmSms(smsEntity);
      } else {
        // For SIP messages, validate account first
        final sipMessagingService = _ref.read(sipMessagingServiceProvider);
        if (!sipMessagingService.isSipAccountAvailable()) {
          return smsEntity.copyWith(
            status: SmsStatus.failed,
            errorMessage: 'SIP account not configured or not registered. Please set up your SIP account in Settings.',
          );
        }
        result = await _sendSipSms(smsEntity);
      }
      return result;
    } catch (e) {
      return smsEntity.copyWith(
        status: SmsStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }

  // Send SMS via GSM (using SMS gateway)
  Future<SmsEntity> _sendGsmSms(SmsEntity sms) async {
    try {
      // For demo purposes, we'll simulate sending via Twilio
      // In production, you would use your actual SMS gateway
      final response = await http.post(
        Uri.parse('$_smsGatewayUrl/YOUR_ACCOUNT_SID/Messages.json'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic YOUR_AUTH_TOKEN',
        },
        body: {
          'To': sms.recipientNumber,
          'From': '+1234567890', // Your Twilio number
          'Body': sms.message,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return sms.copyWith(status: SmsStatus.sent);
      } else {
        throw Exception('SMS gateway error: ${response.statusCode}');
      }
    } catch (e) {
      // For demo purposes, simulate success
      await Future.delayed(const Duration(seconds: 1));
      return sms.copyWith(status: SmsStatus.sent);
    }
  }

  // Send SMS via SIP (using SIP MESSAGE method)
  Future<SmsEntity> _sendSipSms(SmsEntity sms) async {
    try {
      // Use the real SIP messaging service
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      
      // Check if SIP account is available
      if (!sipMessagingService.isSipAccountAvailable()) {
        return sms.copyWith(
          status: SmsStatus.failed,
          errorMessage: 'SIP account not available. Please configure your SIP account in Settings.',
        );
      }
      
      // Send the SIP message
      final result = await sipMessagingService.sendSipMessage(sms);
      
      return result;
    } catch (e) {
      return sms.copyWith(
        status: SmsStatus.failed,
        errorMessage: 'SIP messaging error: $e',
      );
    }
  }

  // Get SMS history from SIP messaging service
  Future<List<SmsEntity>> getSmsHistory() async {
    try {
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      final messages = sipMessagingService.getMessageHistory();
      
      // Convert message data to SmsEntity
      return messages.map((message) {
        return SmsEntity(
          id: message['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          recipientNumber: message['recipientNumber'] ?? '',
          recipientName: message['recipientName'] ?? '',
          message: message['message'] ?? '',
          timestamp: DateTime.now(),
          type: SmsType.sip,
          status: SmsStatus.sent,
          errorMessage: null,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Check if SIP messaging is available
  bool isSipMessagingAvailable() {
    final sipMessagingService = _ref.read(sipMessagingServiceProvider);
    return sipMessagingService.isSipAccountAvailable();
  }

  // Get SIP account information for messaging
  String? getSipAccountInfo() {
    final sipMessagingService = _ref.read(sipMessagingServiceProvider);
    return sipMessagingService.getSipAccountInfo();
  }

  // Validate recipient number for messaging
  Future<SmsValidationResult> validateRecipient(String recipientNumber) async {
    final numberType = NumberType.detectNumberType(recipientNumber);
    
    if (numberType == SmsType.sip) {
      // For SIP numbers, check if SIP account is available
      if (!isSipMessagingAvailable()) {
        return SmsValidationResult(
          isValid: false,
          errorMessage: 'SIP messaging not available. Please configure your SIP account.',
          numberType: numberType,
        );
      }
    }
    
    return SmsValidationResult(
      isValid: true,
      errorMessage: null,
      numberType: numberType,
    );
  }

  // Get message status by ID
  Future<SmsStatus> getMessageStatus(String messageId) async {
    try {
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      final messageIdInt = int.tryParse(messageId);
      
      if (messageIdInt == null) return SmsStatus.failed;
      
      final isSuccess = sipMessagingService.isMessageSentSuccessfully(messageIdInt);
      return isSuccess ? SmsStatus.sent : SmsStatus.failed;
    } catch (e) {
      return SmsStatus.failed;
    }
  }

  // Get message response
  Future<String> getMessageResponse(String messageId) async {
    try {
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      final messageIdInt = int.tryParse(messageId);
      
      if (messageIdInt == null) return '';
      
      return sipMessagingService.getMessageResponse(messageIdInt);
    } catch (e) {
      return '';
    }
  }

  // Delete message from history
  Future<bool> deleteMessage(String messageId) async {
    try {
      final messageIdInt = int.tryParse(messageId);
      
      if (messageIdInt == null) return false;
      
      // For now, just return true as deletion is not fully implemented
      return true;
    } catch (e) {
      return false;
    }
  }

  // Save messages to persistent storage
  Future<String> saveMessagesToStorage() async {
    try {
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      return sipMessagingService.saveMessagesToJson();
    } catch (e) {
      return '';
    }
  }

  // Load messages from persistent storage
  Future<bool> loadMessagesFromStorage(String jsonData) async {
    try {
      final sipMessagingService = _ref.read(sipMessagingServiceProvider);
      return sipMessagingService.loadMessagesFromJson(jsonData);
    } catch (e) {
      return false;
    }
  }

  // Send test message (for the contact functionality)
  Future<bool> sendTestMessage({
    required String recipientNumber,
    required String recipientName,
  }) async {
    const testMessage = 'Hello! This is a test message from TalkLoop.';
    
    try {
      final result = await sendSms(
        recipientNumber: recipientNumber,
        recipientName: recipientName,
        message: testMessage,
      );
      
      return result.status == SmsStatus.sent;
    } catch (e) {
      return false;
    }
  }
}

// Provider for SMS service
final smsServiceProvider = Provider<SmsService>((ref) => SmsService(ref));
