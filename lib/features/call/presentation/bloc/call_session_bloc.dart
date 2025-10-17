import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'call_session_event.dart';
import 'call_session_state.dart';
import '../../infrastructure/siprix_adapter.dart';
import '../../domain/call_status.dart';

class CallSessionBloc extends Bloc<CallSessionEvent, CallSessionState> {
  final WidgetRef ref;
  
  CallSessionBloc(this.ref) : super(const CallSessionState()) {
    on<StartCall>(_onStartCall);
    on<Answer>(_onAnswer);
    on<End>(_onEnd);
    on<ToggleMute>(_onToggleMute);
    on<Hold>(_onHold);
    on<Resume>(_onResume);
    on<SendDtmf>(_onDtmf);
  }

  Future<void> _onStartCall(StartCall event, Emitter<CallSessionState> emit) async {
    final accounts = ref.read(accountsModelProvider);
    
    if (accounts.selAccountId == null) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'No SIP account'));
      return;
    }
    
    emit(state.copyWith(phase: CallStatus.dialing, to: event.to));
    
    try {
      // TODO: Implement actual Siprix call
      // For now, simulate a call
      await Future.delayed(const Duration(seconds: 1));
      emit(state.copyWith(phase: CallStatus.ringing, callId: 1));
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: err.toString()));
    }
  }

  Future<void> _onAnswer(Answer event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix answer
    emit(state.copyWith(phase: CallStatus.connected, callId: event.callId));
  }

  Future<void> _onEnd(End event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix hangup
    emit(state.copyWith(phase: CallStatus.ended));
  }

  Future<void> _onToggleMute(ToggleMute event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix mute
    final newMuted = !state.muted;
    emit(state.copyWith(muted: newMuted));
  }

  Future<void> _onHold(Hold event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix hold
    emit(state.copyWith(phase: CallStatus.onHold));
  }

  Future<void> _onResume(Resume event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix resume
    emit(state.copyWith(phase: CallStatus.connected));
  }

  Future<void> _onDtmf(SendDtmf event, Emitter<CallSessionState> emit) async {
    // TODO: Implement actual Siprix DTMF
  }
}
