import 'package:permission_handler/permission_handler.dart';

class PermissionHandler {
  static Future<bool> requestAudioPermissions() async {
    // Request microphone permission
    final microphoneStatus = await Permission.microphone.request();
    
    if (microphoneStatus.isGranted) {
      print('✅ Microphone permission granted');
      return true;
    } else {
      print('❌ Microphone permission denied');
      return false;
    }
  }
  
  static Future<bool> requestVoIPPermissions() async {
    // Request all necessary permissions for VoIP
    final permissions = [
      Permission.microphone,
      Permission.phone,
      Permission.notification,
    ];
    
    final statuses = await permissions.request();
    
    bool allGranted = true;
    for (final status in statuses.values) {
      if (!status.isGranted) {
        allGranted = false;
        break;
      }
    }
    
    if (allGranted) {
      print('✅ All VoIP permissions granted');
    } else {
      print('❌ Some VoIP permissions denied');
    }
    
    return allGranted;
  }
  
  static Future<bool> checkAudioPermissions() async {
    final microphoneStatus = await Permission.microphone.status;
    return microphoneStatus.isGranted;
  }
}

