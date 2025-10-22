import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/message_entity.dart';
import '../../domain/chat_entity.dart';
import '../../infrastructure/chat_service.dart';
import 'package:siprix_voip_sdk/messages_model.dart';
import '../../../call/infrastructure/siprix_adapter.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends ConsumerStatefulWidget {
  final ChatEntity chat;

  const ChatPage({super.key, required this.chat});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Messages list - starts empty for new conversations
  final List<MessageEntity> _messages = [];

  @override
  void initState() {
    super.initState();
    // Load messages from SIP model when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessagesFromSipModel();
      _listenToSipMessages();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D1117) : const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child:
                  widget.chat.avatarUrl != null
                      ? ClipOval(
                        child: Image.network(
                          widget.chat.avatarUrl!,
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              color: Colors.white,
                            );
                          },
                        ),
                      )
                      : const Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  /*Text(
                    'Online',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),*/
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed:
                () => _showSnackBar('Video call functionality coming soon'),
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed:
                () => _showSnackBar('Voice call functionality coming soon'),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'info':
                  _showSnackBar('Chat info coming soon');
                  break;
                case 'search':
                  _showSnackBar('Search functionality coming soon');
                  break;
                case 'media':
                  _showSnackBar('Media gallery coming soon');
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'info',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline),
                        SizedBox(width: 8),
                        Text('Chat Info'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'search',
                    child: Row(
                      children: [
                        Icon(Icons.search),
                        SizedBox(width: 8),
                        Text('Search'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'media',
                    child: Row(
                      children: [
                        Icon(Icons.photo_library),
                        SizedBox(width: 8),
                        Text('Media'),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child:
                _messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        final isMe = message.senderId == 'me';

                        return MessageBubble(
                          message: message,
                          isMe: isMe,
                          onTap: () => _handleMessageTap(message),
                          onLongPress: () => _handleMessageLongPress(message),
                        );
                      },
                    ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.emoji_emotions),
                  onPressed: () => _showSnackBar('Emoji picker coming soon'),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          isDark ? const Color(0xFF2F2F2F) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () => _showSnackBar('File attachment coming soon'),
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed:
                      () => _showSnackBar('Camera functionality coming soon'),
                ),
                IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () => _showSnackBar('Voice recording coming soon'),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleMessageTap(MessageEntity message) {
    if (message.type == MessageType.audio) {
      HapticFeedback.lightImpact();
      _showSnackBar('Audio playback: ${message.audioUrl ?? 'No audio URL'}');
    } else if (message.type == MessageType.image) {
      HapticFeedback.lightImpact();
      _showSnackBar('Image preview: ${message.imageUrl ?? 'No image URL'}');
    } else if (message.type == MessageType.video) {
      HapticFeedback.lightImpact();
      _showSnackBar('Video playback: ${message.videoUrl ?? 'No video URL'}');
    }
  }

  void _handleMessageLongPress(MessageEntity message) {
    HapticFeedback.mediumImpact();

    if (message.type == MessageType.audio) {
      _showAudioInfoDialog(message);
    } else if (message.type == MessageType.image) {
      _showImageInfoDialog(message);
    } else {
      _showMessageOptionsDialog(message);
    }
  }

  void _showAudioInfoDialog(MessageEntity message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Audio Message Info'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Duration: ${_formatDuration(message.audioDuration ?? 0)}',
                ),
                Text('Status: ${message.status.name}'),
                Text('Time: ${_formatTime(message.timestamp)}'),
                if (message.audioUrl != null) Text('URL: ${message.audioUrl}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showSnackBar('Audio downloaded');
                },
                child: const Text('Download'),
              ),
            ],
          ),
    );
  }

  void _showImageInfoDialog(MessageEntity message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Image Message Info'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status: ${message.status.name}'),
                Text('Time: ${_formatTime(message.timestamp)}'),
                if (message.imageUrl != null) Text('URL: ${message.imageUrl}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showSnackBar('Image saved to gallery');
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showMessageOptionsDialog(MessageEntity message) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.copy),
                  title: const Text('Copy'),
                  onTap: () {
                    Navigator.pop(context);
                    Clipboard.setData(ClipboardData(text: message.content));
                    _showSnackBar('Message copied to clipboard');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.reply),
                  title: const Text('Reply'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Reply functionality coming soon');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forward),
                  title: const Text('Forward'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Forward functionality coming soon');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Delete functionality coming soon');
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // Create new message
    final message = MessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: widget.chat.id,
      senderId: 'me',
      content: text,
      type: MessageType.text,
      status: MessageStatus.sending,
      timestamp: DateTime.now(),
    );

    // Add message to list
    setState(() {
      _messages.add(message);
    });

    // Clear input
    _messageController.clear();

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // Send message via chat service (SIP or GSM)
    await _sendMessageViaService(text, message);
  }

  Future<void> _sendMessageViaService(
    String text,
    MessageEntity message,
  ) async {
    try {
      final chatService = ref.read(chatServiceProvider);

      // Get recipient number from chat participants
      final recipientNumber =
          widget.chat.participants.isNotEmpty
              ? widget.chat.participants.first
              : widget.chat.id;

      // Send message via chat service
      final result = await chatService.sendMessage(
        chatId: widget.chat.id,
        recipientNumber: recipientNumber,
        recipientName: widget.chat.name,
        content: text,
      );

      // Update message status
      if (mounted) {
        setState(() {
          final messageIndex = _messages.indexWhere((m) => m.id == message.id);
          if (messageIndex != -1) {
            _messages[messageIndex] = result;
          }
        });
      }
    } catch (e) {
      // Update message status to failed
      if (mounted) {
        setState(() {
          final messageIndex = _messages.indexWhere((m) => m.id == message.id);
          if (messageIndex != -1) {
            _messages[messageIndex] = message.copyWith(
              status: MessageStatus.failed,
              metadata: {'error': e.toString()},
            );
          }
        });
      }
    }
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: isDark ? const Color(0xFF424242) : const Color(0xFF9E9E9E),
          ),
          const SizedBox(height: 16),
          Text(
            'Start a conversation',
            style: TextStyle(
              color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Send your first message to ${widget.chat.name}',
            style: TextStyle(
              color: isDark ? const Color(0xFF757575) : const Color(0xFF9E9E9E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inHours > 0) {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  // Load messages from SIP model
  Future<void> _loadMessagesFromSipModel() async {
    try {
      final chatService = ref.read(chatServiceProvider);
      final messages = await chatService.getChatHistory(widget.chat.id);
      
      if (mounted) {
        setState(() {
          _messages.clear();
          _messages.addAll(messages);
        });
      }
    } catch (e) {
      // Handle error silently or show a snackbar
      _showSnackBar('Failed to load messages: ${e.toString()}');
    }
  }

  // Convert SIP MessageModel to MessageEntity
  MessageEntity _convertSipMessageToEntity(MessageModel sipMessage, String chatId) {
    return MessageEntity(
      id: sipMessage.myMessageId.toString(),
      chatId: chatId,
      senderId: sipMessage.isIncoming ? sipMessage.ext : 'me',
      content: sipMessage.body,
      type: MessageType.text,
      status: sipMessage.sentSuccess ? MessageStatus.sent : MessageStatus.failed,
      timestamp: DateTime.now(), // You might want to parse from SIP message timestamp
    );
  }

  // Listen to SIP message model changes
  void _listenToSipMessages() {
    final messagesModel = ref.read(messageModelProvider);
    messagesModel.addListener(() {
      // Convert SIP messages to our format and update UI
      final sipMessages = <MessageEntity>[];
      for (int i = 0; i < messagesModel.length; i++) {
        final sipMessage = messagesModel[i];
        // Filter messages for this chat
        if (sipMessage.ext.contains(widget.chat.id) || widget.chat.id.contains(sipMessage.ext)) {
          sipMessages.add(_convertSipMessageToEntity(sipMessage, widget.chat.id));
        }
      }
      
      if (mounted) {
        setState(() {
          _messages.clear();
          _messages.addAll(sipMessages);
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
