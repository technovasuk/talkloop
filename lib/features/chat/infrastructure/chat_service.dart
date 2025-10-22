import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/message_entity.dart';
import '../../call/infrastructure/siprix_adapter.dart';
import 'package:siprix_voip_sdk/messages_model.dart';

class ChatService {
  final Ref _ref;

  ChatService(this._ref);

  // Send a message via SIP using SDK MessagesModel
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String recipientNumber,
    required String recipientName,
    required String content,
  }) async {
    final messageId = DateTime.now().millisecondsSinceEpoch.toString();
    
    // Create message entity
    final message = MessageEntity(
      id: messageId,
      chatId: chatId,
      senderId: 'me',
      content: content,
      type: MessageType.text,
      status: MessageStatus.sending,
      timestamp: DateTime.now(),
    );

    try {
      // Get accounts and messages model from SDK
      final accounts = _ref.read(accountsModelProvider);
      final messagesModel = _ref.read(messageModelProvider);
      
      if (accounts.selAccountId == null) {
        return message.copyWith(
          status: MessageStatus.failed,
          metadata: {'error': 'SIP account not configured'},
        );
      }

      // Format recipient to match account scheme
      final formattedRecipient = _formatRecipientForSip(recipientNumber);
      print('Formatted recipient: $formattedRecipient');
      
      // Debug: Print account information
      try {
        final accountUri = accounts.getUri(accounts.selAccountId!);
        print('Account URI: $accountUri');
        print('Account ID: ${accounts.selAccountId}');
      } catch (e) {
        print('Error getting account info: $e');
      }
      
      // Create MessageDestination for SIP messaging
      final messageDest = MessageDestination(
        formattedRecipient,        // toExt - formatted to match account scheme
        accounts.selAccountId!,   // fromAccId
        content,                   // body
      );
      
      print('MessageDestination: toExt=${messageDest.toExt}, fromAccId=${messageDest.fromAccId}, body=${messageDest.body}');

      // Send message using SDK's MessagesModel.send() method
      await messagesModel.send(messageDest);

      // Update message status to sent
      final updatedMessage = message.copyWith(
        status: MessageStatus.sent,
      );

      return updatedMessage;
    } catch (e) {
      // Return message with failed status
      return message.copyWith(
        status: MessageStatus.failed,
        metadata: {'error': e.toString()},
      );
    }
  }

  // Get chat history from SDK messages model
  Future<List<MessageEntity>> getChatHistory(String chatId) async {
    try {
      final messagesModel = _ref.read(messageModelProvider);
      final List<MessageEntity> chatMessages = [];
      
      // Convert SDK messages to our MessageEntity format
      for (int i = 0; i < messagesModel.length; i++) {
        final sdkMessage = messagesModel[i];
        
        // Filter messages for this chat (you might need to adjust this logic)
        if (sdkMessage.ext.contains(chatId) || chatId.contains(sdkMessage.ext)) {
          final message = MessageEntity(
            id: sdkMessage.myMessageId.toString(),
            chatId: chatId,
            senderId: sdkMessage.isIncoming ? sdkMessage.ext : 'me',
            content: sdkMessage.body,
            type: MessageType.text,
            status: sdkMessage.sentSuccess ? MessageStatus.sent : MessageStatus.failed,
            timestamp: DateTime.now(), // You might want to parse from SDK message
          );
          chatMessages.add(message);
        }
      }
      
      return chatMessages;
    } catch (e) {
      return [];
    }
  }

  // Load messages from SIP model persistence
  Future<void> loadMessagesFromSipModel() async {
    try {
      // The SIP model handles persistence automatically
      // This method can be used to trigger loading if needed
    } catch (e) {
      // Handle error
    }
  }

  // Load messages from persistent storage
  Future<void> loadMessagesFromStorage() async {
    try {
      // Load messages from JSON storage if available
      // This would typically be called during app initialization
      // messagesModel.loadFromJson(storedJsonString);
    } catch (e) {
      // Handle error
    }
  }

  // Save messages to SIP model persistence
  Future<void> saveMessagesToSipModel() async {
    try {
      // The SIP model handles persistence automatically
      // This method can be used to trigger saving if needed
    } catch (e) {
      // Handle error
    }
  }

  // Save message to local storage (handled by SDK)
  Future<void> saveMessage(MessageEntity message) async {
    // SDK handles message persistence automatically
  }

  /// Format recipient number to match the account's SIP scheme
  String _formatRecipientForSip(String recipientNumber) {
    // Get the account URI to determine the correct scheme
    final accounts = _ref.read(accountsModelProvider);
    final accountId = accounts.selAccountId;
    
    if (accountId != null) {
      try {
        final accountUri = accounts.getUri(accountId);
        print('Account URI: $accountUri');
        
        // Determine the scheme from the account URI
        String accountScheme = 'sip:';
        if (accountUri.startsWith('sips:')) {
          accountScheme = 'sips:';
        } else if (accountUri.startsWith('sip:')) {
          accountScheme = 'sip:';
        }
        
        // Format the recipient to match the account scheme
        if (recipientNumber.startsWith('sip:') || recipientNumber.startsWith('sips:')) {
          // Replace existing scheme with account scheme
          final cleanNumber = recipientNumber.replaceFirst(RegExp(r'^(sip|sips):'), '');
          return '$accountScheme$cleanNumber';
        }
        
        // For plain numbers, add the account scheme
        return '$accountScheme$recipientNumber';
      } catch (e) {
        print('Error getting account URI: $e');
        // Fallback to sip:// scheme
        return _formatRecipientForSipFallback(recipientNumber);
      }
    }
    
    // Fallback if no account is available
    return _formatRecipientForSipFallback(recipientNumber);
  }

  /// Fallback formatting when account URI is not available
  String _formatRecipientForSipFallback(String recipientNumber) {
    // If it already has a scheme, replace sips:// with sip://
    if (recipientNumber.startsWith('sips://')) {
      return recipientNumber.replaceFirst('sips://', 'sip://');
    }
    
    // If it has sip:// already, use as is
    if (recipientNumber.startsWith('sip://')) {
      return recipientNumber;
    }
    
    // If it's just a number or extension, add sip:// scheme
    if (recipientNumber.contains('@')) {
      // It's already a SIP URI format, just add sip:// if missing
      return recipientNumber.startsWith('sip:') ? recipientNumber : 'sip:$recipientNumber';
    }
    
    // For plain numbers, format as sip://number
    return 'sip:$recipientNumber';
  }
}

// Provider for ChatService
final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService(ref);
});
