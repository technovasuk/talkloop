import 'call_status.dart';

class CallHistoryEntity {
  final String id;
  final String phoneNumber;
  final String? contactName;
  final CallStatus status;
  final DateTime startTime;
  final DateTime? endTime;
  final int? duration; // Duration in seconds
  final bool isIncoming;
  final String? notes;

  const CallHistoryEntity({
    required this.id,
    required this.phoneNumber,
    this.contactName,
    required this.status,
    required this.startTime,
    this.endTime,
    this.duration,
    this.isIncoming = false,
    this.notes,
  });

  // Calculate duration if not provided
  int get calculatedDuration {
    if (duration != null) return duration!;
    if (endTime != null) {
      return endTime!.difference(startTime).inSeconds;
    }
    return 0;
  }

  // Format duration as MM:SS
  String get formattedDuration {
    final totalSeconds = calculatedDuration;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Get status display text
  String get statusText {
    switch (status) {
      case CallStatus.connected:
        return 'Connected';
      case CallStatus.ended:
        return 'Ended';
      case CallStatus.failed:
        return 'Failed';
      case CallStatus.dialing:
        return 'Dialing';
      case CallStatus.ringing:
        return 'Ringing';
      case CallStatus.onHold:
        return 'On Hold';
      case CallStatus.idle:
        return 'Idle';
    }
  }

  // Get status color
  int get statusColor {
    switch (status) {
      case CallStatus.connected:
      case CallStatus.ended:
        return 0xFF4CAF50; // Green
      case CallStatus.failed:
        return 0xFFF44336; // Red
      case CallStatus.dialing:
      case CallStatus.ringing:
        return 0xFF2196F3; // Blue
      case CallStatus.onHold:
        return 0xFFFFC107; // Amber
      case CallStatus.idle:
        return 0xFF9E9E9E; // Grey
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'contactName': contactName,
      'status': status.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration,
      'isIncoming': isIncoming,
      'notes': notes,
    };
  }

  factory CallHistoryEntity.fromJson(Map<String, dynamic> json) {
    return CallHistoryEntity(
      id: json['id'],
      phoneNumber: json['phoneNumber'],
      contactName: json['contactName'],
      status: CallStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => CallStatus.idle,
      ),
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'],
      isIncoming: json['isIncoming'] ?? false,
      notes: json['notes'],
    );
  }

  CallHistoryEntity copyWith({
    String? id,
    String? phoneNumber,
    String? contactName,
    CallStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    bool? isIncoming,
    String? notes,
  }) {
    return CallHistoryEntity(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      contactName: contactName ?? this.contactName,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      isIncoming: isIncoming ?? this.isIncoming,
      notes: notes ?? this.notes,
    );
  }
}
