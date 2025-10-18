import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/notification_entity.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  bool _showUnreadOnly = true;
  List<NotificationEntity> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    setState(() {
      _notifications = [
        NotificationEntity(
          id: '1',
          title: 'Missed Call from Simon',
          date: '12 Jan 2025',
          iconPath: 'assets/images/simon_avatar.png',
          isRead: false,
          type: NotificationType.missedCall,
        ),
        NotificationEntity(
          id: '2',
          title: 'New voicemail from +1 202-555-0178',
          date: '12 Jan 2025',
          iconPath: 'voicemail',
          isRead: false,
          type: NotificationType.voicemail,
        ),
        NotificationEntity(
          id: '3',
          title: 'Transcription for your last team meeting is ready.',
          date: '12 Jan 2025',
          iconPath: 'transcription',
          isRead: false,
          type: NotificationType.transcription,
        ),
        NotificationEntity(
          id: '4',
          title: 'New voicemail from +1 202-555-0178',
          date: '11 Jan 2025',
          iconPath: 'voicemail',
          isRead: true,
          type: NotificationType.voicemail,
        ),
        NotificationEntity(
          id: '5',
          title: 'Transcription for your last team meeting is ready.',
          date: '11 Jan 2025',
          iconPath: 'transcription',
          isRead: true,
          type: NotificationType.transcription,
        ),
      ];
    });
  }

  void _toggleReadStatus(String notificationId) {
    setState(() {
      _notifications = _notifications.map((notification) {
        if (notification.id == notificationId) {
          return notification.copyWith(isRead: !notification.isRead);
        }
        return notification;
      }).toList();
    });
  }

  void _toggleFilter() {
    setState(() {
      _showUnreadOnly = !_showUnreadOnly;
    });
  }

  List<NotificationEntity> get _filteredNotifications {
    if (_showUnreadOnly) {
      return _notifications.where((n) => !n.isRead).toList();
    }
    return _notifications;
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;
  int get _totalCount => _notifications.length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F1F1F) : const Color(0xFF075E54),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterTab(
                    'Unread',
                    _unreadCount,
                    _showUnreadOnly,
                    isDark,
                  ),
                ),
                Expanded(
                  child: _buildFilterTab(
                    'All',
                    _totalCount,
                    !_showUnreadOnly,
                    isDark,
                  ),
                ),
              ],
            ),
          ),
          // Notifications list
          Expanded(
            child: _filteredNotifications.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: _filteredNotifications.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE0E0E0),
                    ),
                    itemBuilder: (context, index) {
                      final notification = _filteredNotifications[index];
                      return _buildNotificationItem(notification, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, int count, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: _toggleFilter,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF2F2F2F) : const Color(0xFFF5F5F5))
              : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF424242),
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? const Color(0xFF424242) : const Color(0xFF2196F3))
                    : (isDark ? const Color(0xFF424242) : const Color(0xFF2196F3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(NotificationEntity notification, bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: _buildNotificationIcon(notification, isDark),
        title: Text(
          notification.title,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF424242),
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          notification.date,
          style: TextStyle(
            color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
            fontSize: 14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                notification.isRead ? Icons.mark_email_read : Icons.mark_email_unread,
                color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
                size: 20,
              ),
              onPressed: () => _toggleReadStatus(notification.id),
            ),
          ],
        ),
        onTap: () => _toggleReadStatus(notification.id),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationEntity notification, bool isDark) {
    Widget iconWidget;
    
    switch (notification.type) {
      case NotificationType.missedCall:
        iconWidget = CircleAvatar(
          radius: 20,
          backgroundColor: isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE0E0E0),
          child: const Icon(
            Icons.person,
            color: Colors.grey,
            size: 24,
          ),
        );
        break;
      case NotificationType.voicemail:
        iconWidget = CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFF4CAF50),
          child: const Icon(
            Icons.voicemail,
            color: Colors.white,
            size: 20,
          ),
        );
        break;
      case NotificationType.transcription:
        iconWidget = CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFF4CAF50),
          child: const Icon(
            Icons.description,
            color: Colors.white,
            size: 20,
          ),
        );
        break;
      default:
        iconWidget = CircleAvatar(
          radius: 20,
          backgroundColor: isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE0E0E0),
          child: const Icon(
            Icons.notifications,
            color: Colors.grey,
            size: 20,
          ),
        );
    }
    
    return iconWidget;
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: isDark ? const Color(0xFF424242) : const Color(0xFF9E9E9E),
          ),
          const SizedBox(height: 16),
          Text(
            _showUnreadOnly ? 'No unread notifications' : 'No notifications',
            style: TextStyle(
              color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

