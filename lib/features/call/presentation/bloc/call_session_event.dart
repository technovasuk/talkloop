abstract class CallSessionEvent {}

class RegisterSIP extends CallSessionEvent {}

class StartCall extends CallSessionEvent {
  final String to;
  StartCall(this.to);
}

class Incoming extends CallSessionEvent {
  final int callId;
  Incoming(this.callId);
}

class Answer extends CallSessionEvent {
  final int callId;
  Answer(this.callId);
}

class End extends CallSessionEvent {
  final int callId;
  End(this.callId);
}

class ToggleMute extends CallSessionEvent {
  final int callId;
  ToggleMute(this.callId);
}

class Hold extends CallSessionEvent {
  final int callId;
  Hold(this.callId);
}

class Resume extends CallSessionEvent {
  final int callId;
  Resume(this.callId);
}

class SendDtmf extends CallSessionEvent {
  final int callId;
  final String tone;
  SendDtmf(this.callId, this.tone);
}

class ToggleSpeaker extends CallSessionEvent {
  final int callId;
  ToggleSpeaker(this.callId);
}

class ResetCallState extends CallSessionEvent {}
