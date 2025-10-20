import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/chat_entity.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  // 模拟聊天数据
  final List<ChatEntity> _chats = [
    ChatEntity(
      id: '1',
      name: 'John Doe',
      avatarUrl: null,
      lastMessage: 'Hey, how are you doing?',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      isGroup: false,
      participants: ['me', 'john'],
    ),
    ChatEntity(
      id: '2',
      name: 'Jane Smith',
      avatarUrl: null,
      lastMessage: 'Thanks for the audio message!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      unreadCount: 0,
      isGroup: false,
      participants: ['me', 'jane'],
    ),
    ChatEntity(
      id: '3',
      name: 'Work Team',
      avatarUrl: null,
      lastMessage: 'Meeting at 3 PM today',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
      unreadCount: 5,
      isGroup: true,
      participants: ['me', 'john', 'jane', 'bob'],
    ),
    ChatEntity(
      id: '4',
      name: 'Mom',
      avatarUrl: null,
      lastMessage: 'Call me when you get home',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 1,
      isGroup: false,
      participants: ['me', 'mom'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D1117) : const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/talkloop.png',
              color: Theme.of(context).brightness == Brightness.dark ? null : Colors.white,
              height: 40,
              width: 60,
            ),
            const Text('Messages', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.add_ic_call),
            onPressed: () => context.push('/dial'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _chats.length,
        itemBuilder: (context, index) {
          final chat = _chats[index];
          return _buildChatItem(chat, isDark);
        },
      ),
      floatingActionButton: FloatingActionButton(/*
        backgroundColor:
            isDark ? const Color(0xFF075E54) : const Color(0xFF075E54),*/
        onPressed: () => _showSnackBar('New chat functionality coming soon'),
        child: const Icon(Icons.chat, ),
      ),
    );
  }

  Widget _buildChatItem(ChatEntity chat, bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor:
              isDark ? const Color(0xFF075E54) : const Color(0xFF075E54),
          child:
              chat.avatarUrl != null
                  ? ClipOval(
                    child: Image.network(
                      chat.avatarUrl!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          chat.isGroup ? Icons.group : Icons.person,
                          color: Colors.white,
                          size: 25,
                        );
                      },
                    ),
                  )
                  : Icon(
                    chat.isGroup ? Icons.group : Icons.person,
                    color: Colors.white,
                    size: 25,
                  ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                chat.name,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF424242),
                  fontSize: 16,
                  fontWeight:
                      chat.unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                ),
              ),
            ),
            if (chat.unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? const Color(0xFF075E54)
                          : const Color(0xFF075E54),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  chat.unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                chat.lastMessage,
                style: TextStyle(
                  color:
                      isDark
                          ? const Color(0xFF9E9E9E)
                          : const Color(0xFF757575),
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatTime(chat.lastMessageTime),
              style: TextStyle(
                color:
                    isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
                fontSize: 12,
              ),
            ),
          ],
        ),
        onTap: () {
          context.push('/chat', extra: {'chat': chat});
        },
        onLongPress: () => _showChatOptions(chat),
      ),
    );
  }

  void _showChatOptions(ChatEntity chat) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Chat Info'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Chat info for ${chat.name}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_off),
                  title: const Text('Mute Notifications'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Notifications muted for ${chat.name}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.archive),
                  title: const Text('Archive Chat'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Chat archived: ${chat.name}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Delete Chat'),
                  onTap: () {
                    Navigator.pop(context);
                    _showSnackBar('Delete chat: ${chat.name}');
                  },
                ),
              ],
            ),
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
      return '${timestamp.day}/${timestamp.month}';
    } else if (difference.inHours > 0) {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
