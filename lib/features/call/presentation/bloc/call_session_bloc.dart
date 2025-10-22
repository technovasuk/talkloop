import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siprix_voip_sdk/calls_model.dart';
import 'call_session_event.dart';
import 'call_session_state.dart';
import '../../infrastructure/siprix_adapter.dart';
import '../../domain/call_status.dart';
import '../../domain/call_history_entity.dart';
import '../../infrastructure/call_history_repository.dart';
import '../../infrastructure/call_history_service.dart';

class CallSessionBloc extends Bloc<CallSessionEvent, CallSessionState> {
  final WidgetRef ref;
  final CallHistoryService _callHistoryService;
  String? _currentCallHistoryId;
  DateTime? _callStartTime;
  bool _callStarted = false;
  
  CallSessionBloc(this.ref, CallHistoryRepository callHistoryRepository) 
      : _callHistoryService = CallHistoryService(),
        super(const CallSessionState()) {
    on<StartCall>(_onStartCall);
    on<Answer>(_onAnswer);
    on<End>(_onEnd);
    on<ToggleMute>(_onToggleMute);
    on<ToggleSpeaker>(_onToggleSpeaker);
    on<Hold>(_onHold);
    on<Resume>(_onResume);
    on<SendDtmf>(_onDtmf);
    on<ResetCallState>(_onResetCallState);
  }

  Future<void> _onStartCall(StartCall event, Emitter<CallSessionState> emit) async {
    // Prevent duplicate calls
    if (_callStarted) {
      print('🚫 Call already started, ignoring duplicate StartCall event');
      return;
    }
    
    _callStarted = true;
    print('🚀 Starting call to: ${event.to}');
    
    final accounts = ref.read(accountsModelProvider);
    final calls = ref.read(callsModelProvider);
    
    print('📞 Account ID: ${accounts.selAccountId}');
    print('📞 Calls model: ${calls.length} existing calls');
    
    if (accounts.selAccountId == null) {
      print('❌ No SIP account found');
      emit(state.copyWith(
        phase: CallStatus.failed, 
        error: 'SIP account not configured. Please set up your SIP account in Settings before making calls.'
      ));
      return;
    }
    
    // Create call history entry
    _callStartTime = DateTime.now();
    _currentCallHistoryId = DateTime.now().millisecondsSinceEpoch.toString();
    
    final callHistory = CallHistoryEntity(
      id: _currentCallHistoryId!,
      phoneNumber: event.to,
      status: CallStatus.dialing,
      startTime: _callStartTime!,
      isIncoming: false,
    );
    
    await _callHistoryService.addCallHistory(callHistory);
    print('📞 Call history entry created for: ${event.to}');
    
    emit(state.copyWith(phase: CallStatus.dialing, to: event.to));
    print('📞 Call state: DIALING');
    
    try {
      // Create destination for the call using CallDestination
      final dest = CallDestination(
        event.to,           // toExt
        accounts.selAccountId!, // fromAccId
        false,              // withVideo (audio only)
      );
      
      print('📞 Creating call destination: ${dest.toExt} from account ${dest.fromAccId}');
      
      // Make the actual Siprix call
      await calls.invite(dest);
      
      print('📞 Call invite sent successfully');
      
      // Get the call ID from the calls model after invite
      final switchedCall = calls.switchedCall();
      final callId = switchedCall?.myCallId;
      
      if (callId != null) {
        emit(state.copyWith(phase: CallStatus.ringing, callId: callId));
        print('📞 Call state: RINGING with ID: $callId');
        
        // Update call history with ringing status
        final updatedCallHistory = callHistory.copyWith(status: CallStatus.ringing);
        await _callHistoryService.updateCallHistory(updatedCallHistory);
      } else {
        emit(state.copyWith(phase: CallStatus.ringing));
        print('📞 Call state: RINGING (no call ID yet)');
        
        // Update call history with ringing status
        final updatedCallHistory = callHistory.copyWith(status: CallStatus.ringing);
        await _callHistoryService.updateCallHistory(updatedCallHistory);
      }
    } catch (err) {
      print('❌ Call failed: $err');
      String userFriendlyError = _getUserFriendlyErrorMessage(err.toString());
      
      // Update call history with failed status
      if (_currentCallHistoryId != null) {
        final failedCallHistory = callHistory.copyWith(
          status: CallStatus.failed,
          endTime: DateTime.now(),
          duration: DateTime.now().difference(_callStartTime!).inSeconds,
        );
        await _callHistoryService.updateCallHistory(failedCallHistory);
      }
      
      emit(state.copyWith(phase: CallStatus.failed, error: userFriendlyError));
      _callStarted = false; // Reset flag on failure
    }
  }

  Future<void> _onAnswer(Answer event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    
    try {
      // Check if call exists and answer it
      if (calls.contains(event.callId)) {
        // Use the switched call to answer
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          await switchedCall.accept();
          emit(state.copyWith(phase: CallStatus.connected, callId: event.callId));
          
          // Update call history with connected status
          if (_currentCallHistoryId != null) {
            final callHistory = CallHistoryEntity(
              id: _currentCallHistoryId!,
              phoneNumber: state.to ?? '',
              status: CallStatus.connected,
              startTime: _callStartTime!,
              isIncoming: true,
            );
            await _callHistoryService.updateCallHistory(callHistory);
          }
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        // Handle test calls that don't exist in the real calls model
        print('📞 Test call answered: ${event.callId}');
        emit(state.copyWith(phase: CallStatus.connected, callId: event.callId));
        
        // Update call history with connected status for test call
        if (_currentCallHistoryId != null) {
          final callHistory = CallHistoryEntity(
            id: _currentCallHistoryId!,
            phoneNumber: state.to ?? 'Test Call',
            status: CallStatus.connected,
            startTime: _callStartTime!,
            isIncoming: true,
          );
          await _callHistoryService.updateCallHistory(callHistory);
        }
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to answer call: ${err.toString()}'));
    }
  }

  // Method to handle incoming call initialization
  Future<void> initializeIncomingCall({
    required int callId,
    required String from,
  }) async {
    print('📞 Initializing incoming call: $from (ID: $callId)');
    
    // Create call history entry for incoming call
    _callStartTime = DateTime.now();
    _currentCallHistoryId = callId.toString();
    
    final callHistory = CallHistoryEntity(
      id: _currentCallHistoryId!,
      phoneNumber: from,
      status: CallStatus.ringing,
      startTime: _callStartTime!,
      isIncoming: true,
    );
    
    await _callHistoryService.addCallHistory(callHistory);
    print('📞 Created incoming call history for: $from');
  }

  Future<void> _onEnd(End event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    final endTime = DateTime.now();
    
    try {
      // Check if call exists and end it
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          await switchedCall.bye();
          emit(state.copyWith(phase: CallStatus.ended));
          
          // Update call history with ended status and duration
          if (_currentCallHistoryId != null && _callStartTime != null) {
            final duration = endTime.difference(_callStartTime!).inSeconds;
            final callHistory = CallHistoryEntity(
              id: _currentCallHistoryId!,
              phoneNumber: state.to ?? '',
              status: CallStatus.ended,
              startTime: _callStartTime!,
              endTime: endTime,
              duration: duration,
              isIncoming: false,
            );
            print('📞 Updating call history: ${callHistory.phoneNumber} - ${callHistory.statusText} - ${callHistory.formattedDuration}');
            await _callHistoryService.updateCallHistory(callHistory);
            print('📞 Call history updated successfully');
          } else {
            print('📞 Warning: Call history not updated - missing call ID or start time');
          }
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        // Handle test calls that don't exist in the real calls model
        print('📞 Test call declined: ${event.callId}');
        emit(state.copyWith(phase: CallStatus.ended));
        
        // Update call history with declined status for test call
        if (_currentCallHistoryId != null && _callStartTime != null) {
          final duration = endTime.difference(_callStartTime!).inSeconds;
          final callHistory = CallHistoryEntity(
            id: _currentCallHistoryId!,
            phoneNumber: state.to ?? 'Test Call',
            status: CallStatus.ended,
            startTime: _callStartTime!,
            endTime: endTime,
            duration: duration,
            isIncoming: true,
          );
          await _callHistoryService.updateCallHistory(callHistory);
        }
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to end call: ${err.toString()}'));
    }
    
    // Reset call tracking variables
    _currentCallHistoryId = null;
    _callStartTime = null;
    _callStarted = false;
  }

  Future<void> _onToggleMute(ToggleMute event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    final newMuted = !state.muted;
    
    try {
      // Check if call exists and toggle mute
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          await switchedCall.muteMic(newMuted);
          emit(state.copyWith(muted: newMuted));
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found'));
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to toggle mute: ${err.toString()}'));
    }
  }

  Future<void> _onHold(Hold event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    
    try {
      // Check if call exists and hold it
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          await switchedCall.hold();
          emit(state.copyWith(phase: CallStatus.onHold));
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found'));
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to hold call: ${err.toString()}'));
    }
  }

  Future<void> _onResume(Resume event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    
    try {
      // Check if call exists and resume it (unhold)
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          // For resume, we need to call hold() again to toggle it
          await switchedCall.hold();
          emit(state.copyWith(phase: CallStatus.connected));
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found'));
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to resume call: ${err.toString()}'));
    }
  }

  Future<void> _onToggleSpeaker(ToggleSpeaker event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    final newSpeakerOn = !state.speakerOn;
    
    try {
      // Check if call exists and toggle speaker
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          // Toggle speaker using the Siprix SDK
          // Note: Siprix SDK may not have direct speaker control
          // This is a placeholder - actual implementation depends on SDK capabilities
          print('🔊 Speaker toggle requested: $newSpeakerOn');
          emit(state.copyWith(speakerOn: newSpeakerOn));
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found'));
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to toggle speaker: ${err.toString()}'));
    }
  }

  Future<void> _onDtmf(SendDtmf event, Emitter<CallSessionState> emit) async {
    final calls = ref.read(callsModelProvider);
    
    try {
      // Check if call exists and send DTMF
      if (calls.contains(event.callId)) {
        final switchedCall = calls.switchedCall();
        if (switchedCall != null && switchedCall.myCallId == event.callId) {
          await switchedCall.sendDtmf(event.tone);
        } else {
          emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found or not active'));
        }
      } else {
        emit(state.copyWith(phase: CallStatus.failed, error: 'Call not found'));
      }
    } catch (err) {
      emit(state.copyWith(phase: CallStatus.failed, error: 'Failed to send DTMF: ${err.toString()}'));
    }
  }

  String _getUserFriendlyErrorMessage(String technicalError) {
    // Convert technical SIP errors to user-friendly messages
    if (technicalError.toLowerCase().contains('network') || 
        technicalError.toLowerCase().contains('connection')) {
      return 'Network connection failed. Please check your internet connection and try again.';
    } else if (technicalError.toLowerCase().contains('timeout')) {
      return 'Call timeout. The other party may not be available. Please try again later.';
    } else if (technicalError.toLowerCase().contains('unauthorized') || 
               technicalError.toLowerCase().contains('authentication')) {
      return 'SIP authentication failed. Please check your SIP account settings.';
    } else if (technicalError.toLowerCase().contains('not found') || 
               technicalError.toLowerCase().contains('invalid')) {
      return 'Invalid phone number or SIP server error. Please check the number and try again.';
    } else if (technicalError.toLowerCase().contains('busy')) {
      return 'The line is busy. Please try again later.';
    } else {
      return 'Call failed. Please check your SIP account settings and try again.';
    }
  }

  Future<void> _onResetCallState(ResetCallState event, Emitter<CallSessionState> emit) async {
    // Reset the call state to idle
    emit(const CallSessionState());
    
    // Reset tracking variables
    _currentCallHistoryId = null;
    _callStartTime = null;
    _callStarted = false;
  }
}
