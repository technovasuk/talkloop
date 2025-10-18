class NotificationEntity {
  final String id;
  final String title;
  final String? subtitle;
  final String date;
  final String iconPath;
  final bool isRead;
  final NotificationType type;

  const NotificationEntity({
    required this.id,
    required this.title,
    this.subtitle,
    required this.date,
    required this.iconPath,
    this.isRead = false,
    required this.type,
  });

  NotificationEntity copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? date,
    String? iconPath,
    bool? isRead,
    NotificationType? type,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date ?? this.date,
      iconPath: iconPath ?? this.iconPath,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}

enum NotificationType {
  missedCall,
  voicemail,
  transcription,
  message,
  system,
}

