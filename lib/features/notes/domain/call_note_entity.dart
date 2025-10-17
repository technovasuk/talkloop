class CallNoteEntity {
  final String id;
  final String callId;
  final String content;
  final DateTime timestamp;
  final String? category;

  const CallNoteEntity({
    required this.id,
    required this.callId,
    required this.content,
    required this.timestamp,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'callId': callId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
    };
  }

  factory CallNoteEntity.fromJson(Map<String, dynamic> json) {
    return CallNoteEntity(
      id: json['id'],
      callId: json['callId'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      category: json['category'],
    );
  }
}
