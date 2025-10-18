import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Configure audio session for VoIP
    configureAudioSession()
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func configureAudioSession() {
    do {
      let audioSession = AVAudioSession.sharedInstance()
      
      // Set category for VoIP calls
      try audioSession.setCategory(.playAndRecord, mode: .voiceChat, options: [
        .allowBluetooth,
        .allowBluetoothA2DP,
        .defaultToSpeaker
      ])
      
      // Activate the audio session
      try audioSession.setActive(true)
      
      print("✅ Audio session configured for VoIP")
    } catch {
      print("❌ Failed to configure audio session: \(error)")
    }
  }
  
  // Handle incoming VoIP calls
  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable : Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    // Handle VoIP push notifications
    print("📞 Received VoIP notification: \(userInfo)")
    completionHandler(.newData)
  }
}
