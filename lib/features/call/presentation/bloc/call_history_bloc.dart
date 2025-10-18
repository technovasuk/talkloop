import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/call_history_entity.dart';
import '../../infrastructure/call_history_repository.dart';
import '../../infrastructure/call_history_service.dart';

// Events
abstract class CallHistoryEvent {}

class LoadCallHistory extends CallHistoryEvent {}

class AddCallHistory extends CallHistoryEvent {
  final CallHistoryEntity callHistory;
  AddCallHistory(this.callHistory);
}

class UpdateCallHistory extends CallHistoryEvent {
  final CallHistoryEntity callHistory;
  UpdateCallHistory(this.callHistory);
}

class DeleteCallHistory extends CallHistoryEvent {
  final String callId;
  DeleteCallHistory(this.callId);
}

class ClearAllCallHistory extends CallHistoryEvent {}

class RedialCall extends CallHistoryEvent {
  final String phoneNumber;
  RedialCall(this.phoneNumber);
}

// States
abstract class CallHistoryState {}

class CallHistoryInitial extends CallHistoryState {}

class CallHistoryLoading extends CallHistoryState {}

class CallHistoryLoaded extends CallHistoryState {
  final List<CallHistoryEntity> callHistory;
  CallHistoryLoaded(this.callHistory);
}

class CallHistoryError extends CallHistoryState {
  final String message;
  CallHistoryError(this.message);
}

// Bloc
class CallHistoryBloc extends Bloc<CallHistoryEvent, CallHistoryState> {
  final CallHistoryRepository _repository;
  final CallHistoryService _service;
  StreamSubscription<List<CallHistoryEntity>>? _subscription;

  CallHistoryBloc(this._repository) 
      : _service = CallHistoryService(),
        super(CallHistoryInitial()) {
    on<LoadCallHistory>(_onLoadCallHistory);
    on<AddCallHistory>(_onAddCallHistory);
    on<UpdateCallHistory>(_onUpdateCallHistory);
    on<DeleteCallHistory>(_onDeleteCallHistory);
    on<ClearAllCallHistory>(_onClearAllCallHistory);
    on<RedialCall>(_onRedialCall);
    
    // Set up stream subscription once in constructor
    _setupStreamSubscription();
  }

  Future<void> _onLoadCallHistory(LoadCallHistory event, Emitter<CallHistoryState> emit) async {
    emit(CallHistoryLoading());
    try {
      final callHistory = await _repository.getAllCallHistory();
      print('📞 Bloc: Loaded ${callHistory.length} call history entries');
      emit(CallHistoryLoaded(callHistory));
    } catch (e) {
      print('📞 Bloc: Error loading call history: $e');
      emit(CallHistoryError('Failed to load call history: $e'));
    }
  }

  Future<void> _onAddCallHistory(AddCallHistory event, Emitter<CallHistoryState> emit) async {
    try {
      await _service.addCallHistory(event.callHistory);
      // The stream will automatically notify listeners
    } catch (e) {
      emit(CallHistoryError('Failed to add call history: $e'));
    }
  }

  Future<void> _onUpdateCallHistory(UpdateCallHistory event, Emitter<CallHistoryState> emit) async {
    try {
      await _service.updateCallHistory(event.callHistory);
      // The stream will automatically notify listeners
    } catch (e) {
      emit(CallHistoryError('Failed to update call history: $e'));
    }
  }

  Future<void> _onDeleteCallHistory(DeleteCallHistory event, Emitter<CallHistoryState> emit) async {
    try {
      await _service.deleteCallHistory(event.callId);
      // The stream will automatically notify listeners
    } catch (e) {
      emit(CallHistoryError('Failed to delete call history: $e'));
    }
  }

  Future<void> _onClearAllCallHistory(ClearAllCallHistory event, Emitter<CallHistoryState> emit) async {
    try {
      await _service.clearAllCallHistory();
      // The stream will automatically notify listeners
    } catch (e) {
      emit(CallHistoryError('Failed to clear call history: $e'));
    }
  }

  Future<void> _onRedialCall(RedialCall event, Emitter<CallHistoryState> emit) async {
    // This event will be handled by the parent widget to trigger a new call
    // The bloc just emits the current state
    if (state is CallHistoryLoaded) {
      emit(state);
    }
  }

  void _setupStreamSubscription() {
    _subscription = _service.callHistoryStream.listen((updatedCallHistory) {
      print('📞 Bloc: Received real-time update with ${updatedCallHistory.length} calls');
      // Only emit if the bloc is not closed and we have a valid state
      if (!isClosed && state is! CallHistoryError) {
        add(LoadCallHistory());
      }
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
