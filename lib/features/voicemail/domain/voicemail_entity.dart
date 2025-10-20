class VoicemailEntity {
  final String id;
  final String callerName;
  final String phoneNumber;
  final DateTime receivedAt;
  final Duration duration;
  final bool isRead;
  final String transcription;

  const VoicemailEntity({
    required this.id,
    required this.callerName,
    required this.phoneNumber,
    required this.receivedAt,
    required this.duration,
    required this.isRead,
    required this.transcription,
  });
}


