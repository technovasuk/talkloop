import 'call_status.dart';

class CallEntity {
  final int id;
  final String to;
  final String from;
  final CallStatus status;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isMuted;
  final bool isOnHold;

  const CallEntity({
    required this.id,
    required this.to,
    required this.from,
    required this.status,
    required this.startTime,
    this.endTime,
    this.isMuted = false,
    this.isOnHold = false,
  });

  CallEntity copyWith({
    int? id,
    String? to,
    String? from,
    CallStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    bool? isMuted,
    bool? isOnHold,
  }) {
    return CallEntity(
      id: id ?? this.id,
      to: to ?? this.to,
      from: from ?? this.from,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isMuted: isMuted ?? this.isMuted,
      isOnHold: isOnHold ?? this.isOnHold,
    );
  }
}
