class CallOutcomeEntity {
  final String id;
  final String leadId;
  final String sessionId;
  final String outcome;
  final String? notes;
  final DateTime timestamp;
  final int? duration; // Call duration in seconds
  final bool isSuccessful;

  const CallOutcomeEntity({
    required this.id,
    required this.leadId,
    required this.sessionId,
    required this.outcome,
    this.notes,
    required this.timestamp,
    this.duration,
    this.isSuccessful = false,
  });

  static const List<String> outcomes = [
    'Connected',
    'No Answer',
    'Busy',
    'Voicemail',
    'Failed',
    'Wrong Number',
    'Do Not Call',
  ];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'leadId': leadId,
      'sessionId': sessionId,
      'outcome': outcome,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
      'duration': duration,
      'isSuccessful': isSuccessful,
    };
  }

  factory CallOutcomeEntity.fromJson(Map<String, dynamic> json) {
    return CallOutcomeEntity(
      id: json['id'],
      leadId: json['leadId'],
      sessionId: json['sessionId'],
      outcome: json['outcome'],
      notes: json['notes'],
      timestamp: DateTime.parse(json['timestamp']),
      duration: json['duration'],
      isSuccessful: json['isSuccessful'] ?? false,
    );
  }
}
