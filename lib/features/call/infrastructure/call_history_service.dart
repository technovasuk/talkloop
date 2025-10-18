import 'dart:async';
import '../domain/call_history_entity.dart';
import 'call_history_repository.dart';

class CallHistoryService {
  static final CallHistoryService _instance = CallHistoryService._internal();
  factory CallHistoryService() => _instance;
  CallHistoryService._internal();

  final CallHistoryRepository _repository = CallHistoryRepository();
  final StreamController<List<CallHistoryEntity>> _callHistoryController = 
      StreamController<List<CallHistoryEntity>>.broadcast();

  Stream<List<CallHistoryEntity>> get callHistoryStream => _callHistoryController.stream;

  // Add a new call history entry and notify listeners
  Future<void> addCallHistory(CallHistoryEntity callHistory) async {
    await _repository.addCallHistory(callHistory);
    await _notifyListeners();
  }

  // Update an existing call history entry and notify listeners
  Future<void> updateCallHistory(CallHistoryEntity updatedCall) async {
    await _repository.updateCallHistory(updatedCall);
    await _notifyListeners();
  }

  // Delete a call history entry and notify listeners
  Future<void> deleteCallHistory(String callId) async {
    await _repository.deleteCallHistory(callId);
    await _notifyListeners();
  }

  // Clear all call history and notify listeners
  Future<void> clearAllCallHistory() async {
    await _repository.clearAllCallHistory();
    await _notifyListeners();
  }

  // Get all call history
  Future<List<CallHistoryEntity>> getAllCallHistory() async {
    return await _repository.getAllCallHistory();
  }

  // Notify all listeners with updated call history
  Future<void> _notifyListeners() async {
    try {
      final callHistory = await _repository.getAllCallHistory();
      _callHistoryController.add(callHistory);
      print('📞 Service: Notified listeners with ${callHistory.length} calls');
    } catch (e) {
      print('📞 Service: Error notifying listeners: $e');
    }
  }

  // Manually trigger a refresh
  Future<void> refresh() async {
    await _notifyListeners();
  }

  void dispose() {
    _callHistoryController.close();
  }
}
