import '../../domain/call_status.dart';

class CallSessionState {
  final CallStatus phase;
  final bool muted;
  final bool speakerOn;
  final String? error;
  final int? callId;
  final String? to;
  final String? from;

  const CallSessionState({
    this.phase = CallStatus.idle,
    this.muted = false,
    this.speakerOn = false,
    this.error,
    this.callId,
    this.to,
    this.from,
  });

  CallSessionState copyWith({
    CallStatus? phase,
    bool? muted,
    bool? speakerOn,
    String? error,
    int? callId,
    String? to,
    String? from,
  }) {
    return CallSessionState(
      phase: phase ?? this.phase,
      muted: muted ?? this.muted,
      speakerOn: speakerOn ?? this.speakerOn,
      error: error,
      callId: callId ?? this.callId,
      to: to ?? this.to,
      from: from ?? this.from,
    );
  }
}
