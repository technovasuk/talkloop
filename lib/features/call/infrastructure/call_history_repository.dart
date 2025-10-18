import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/call_history_entity.dart';

class CallHistoryRepository {
  static const String _callHistoryKey = 'call_history';
  
  // Get all call history entries
  Future<List<CallHistoryEntity>> getAllCallHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? callHistoryJson = prefs.getString(_callHistoryKey);
      
      if (callHistoryJson == null || callHistoryJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> callHistoryList = json.decode(callHistoryJson);
      return callHistoryList
          .map((json) => CallHistoryEntity.fromJson(json))
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime)); // Sort by newest first
    } catch (e) {
      print('Error loading call history: $e');
      return [];
    }
  }

  // Add a new call history entry
  Future<void> addCallHistory(CallHistoryEntity callHistory) async {
    try {
      print('📞 Repository: Adding new call history: ${callHistory.phoneNumber} - ${callHistory.statusText}');
      final List<CallHistoryEntity> existingHistory = await getAllCallHistory();
      existingHistory.insert(0, callHistory); // Add to beginning
      
      // Keep only last 100 entries to prevent storage bloat
      if (existingHistory.length > 100) {
        existingHistory.removeRange(100, existingHistory.length);
      }
      
      final List<Map<String, dynamic>> callHistoryJson = 
          existingHistory.map((call) => call.toJson()).toList();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_callHistoryKey, json.encode(callHistoryJson));
      print('📞 Repository: Call history added successfully. Total calls: ${existingHistory.length}');
    } catch (e) {
      print('Error saving call history: $e');
    }
  }

  // Update an existing call history entry
  Future<void> updateCallHistory(CallHistoryEntity updatedCall) async {
    try {
      print('📞 Repository: Updating call history for ID: ${updatedCall.id}');
      final List<CallHistoryEntity> existingHistory = await getAllCallHistory();
      final int index = existingHistory.indexWhere((call) => call.id == updatedCall.id);
      
      if (index != -1) {
        print('📞 Repository: Found existing call at index $index, updating...');
        existingHistory[index] = updatedCall;
        
        final List<Map<String, dynamic>> callHistoryJson = 
            existingHistory.map((call) => call.toJson()).toList();
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_callHistoryKey, json.encode(callHistoryJson));
        print('📞 Repository: Call history updated successfully. Total calls: ${existingHistory.length}');
      } else {
        print('📞 Repository: Call not found in history, adding as new entry...');
        await addCallHistory(updatedCall);
      }
    } catch (e) {
      print('Error updating call history: $e');
    }
  }

  // Delete a call history entry
  Future<void> deleteCallHistory(String callId) async {
    try {
      final List<CallHistoryEntity> existingHistory = await getAllCallHistory();
      existingHistory.removeWhere((call) => call.id == callId);
      
      final List<Map<String, dynamic>> callHistoryJson = 
          existingHistory.map((call) => call.toJson()).toList();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_callHistoryKey, json.encode(callHistoryJson));
    } catch (e) {
      print('Error deleting call history: $e');
    }
  }

  // Clear all call history
  Future<void> clearAllCallHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_callHistoryKey);
    } catch (e) {
      print('Error clearing call history: $e');
    }
  }

  // Get call history by phone number
  Future<List<CallHistoryEntity>> getCallHistoryByNumber(String phoneNumber) async {
    try {
      final List<CallHistoryEntity> allHistory = await getAllCallHistory();
      return allHistory.where((call) => call.phoneNumber == phoneNumber).toList();
    } catch (e) {
      print('Error getting call history by number: $e');
      return [];
    }
  }

  // Get recent calls (last 10)
  Future<List<CallHistoryEntity>> getRecentCalls({int limit = 10}) async {
    try {
      final List<CallHistoryEntity> allHistory = await getAllCallHistory();
      return allHistory.take(limit).toList();
    } catch (e) {
      print('Error getting recent calls: $e');
      return [];
    }
  }
}
