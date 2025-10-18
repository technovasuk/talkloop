import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/message_entity.dart';
import '../../domain/chat_entity.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatefulWidget {
  final ChatEntity chat;

  const ChatPage({
    super.key,
    required this.chat,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 模拟消息数据
  final List<MessageEntity> _messages = [
    MessageEntity(
      id: '1',
      chatId: '1',
      senderId: 'other',
      content: 'Hello! How are you?',
      type: MessageType.text,
      status: MessageStatus.read,
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    MessageEntity(
      id: '2',
      chatId: '1',
      senderId: 'me',
      content: 'Hi! I\'m doing great, thanks for asking!',
      type: MessageType.text,
      status: MessageStatus.read,
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
    ),
    MessageEntity(
      id: '3',
      chatId: '1',
      senderId: 'other',
      content: 'Check out this audio message',
      type: MessageType.audio,
      status: MessageStatus.read,
      timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
      audioUrl: 'https://example.com/audio.mp3',
      audioDuration: 45,
    ),
    MessageEntity(
      id: '4',
      chatId: '1',
      senderId: 'me',
      content: 'Nice audio! Here\'s a photo for you',
      type: MessageType.image,
      status: MessageStatus.read,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      imageUrl: 'https://example.com/image.jpg',
    ),
  ];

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
      backgroundColor: isDark ? const Color(0xFF0D1117) : const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: widget.chat.avatarUrl != null
                  ? ClipOval(
                      child: Image.network(
                        widget.chat.avatarUrl!,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.person, color: Colors.white);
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
                  Text(
                    'Online',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => _showSnackBar('Video call functionality coming soon'),
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => _showSnackBar('Voice call functionality coming soon'),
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
            itemBuilder: (context) => [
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
            child: ListView.builder(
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
                      color: isDark ? const Color(0xFF2F2F2F) : Colors.grey[100],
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
                  onPressed: () => _showSnackBar('Camera functionality coming soon'),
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
      // 音频消息点击：播放/暂停音频
      HapticFeedback.lightImpact();
      _showSnackBar('Audio playback: ${message.audioUrl ?? 'No audio URL'}');
    } else if (message.type == MessageType.image) {
      // 图片消息点击：显示图片预览
      HapticFeedback.lightImpact();
      _showSnackBar('Image preview: ${message.imageUrl ?? 'No image URL'}');
    } else if (message.type == MessageType.video) {
      // 视频消息点击：播放视频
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
      builder: (context) => AlertDialog(
        title: const Text('Audio Message Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Duration: ${_formatDuration(message.audioDuration ?? 0)}'),
            Text('Status: ${message.status.name}'),
            Text('Time: ${_formatTime(message.timestamp)}'),
            if (message.audioUrl != null)
              Text('URL: ${message.audioUrl}'),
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
      builder: (context) => AlertDialog(
        title: const Text('Image Message Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${message.status.name}'),
            Text('Time: ${_formatTime(message.timestamp)}'),
            if (message.imageUrl != null)
              Text('URL: ${message.imageUrl}'),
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
      builder: (context) => Container(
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

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // 这里可以添加发送消息的逻辑
    _messageController.clear();
    _showSnackBar('Message sent: $text');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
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

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
