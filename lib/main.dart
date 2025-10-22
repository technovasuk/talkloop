
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/theme.dart';
import 'core/routing/app_router.dart';
import 'core/analytics/analytics_service.dart';
import 'features/call/infrastructure/siprix_adapter.dart';
import 'features/call/infrastructure/call_listener_service.dart';
import 'features/notifications/infrastructure/push_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with proper error handling
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // If Firebase is already initialized, this is expected and we can continue
    if (e.toString().contains('duplicate-app')) {
      // Firebase is already initialized, continue
    } else {
      // Re-throw other errors
      rethrow;
    }
  }
  
  // Initialize analytics
  final analytics = AnalyticsService();
  await analytics.initialize();
  
  // Initialize push service for notifications
  final pushService = PushService();
  await pushService.initialize();
  
  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize Siprix once
    ref.read(siprixInitProvider);
    
    // Initialize call listener after Siprix is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCallListener(ref);
    });
    
    return MaterialApp.router(
      title: 'SIP Audio',
      theme: lightWhatsappTheme,
      darkTheme: darkWhatsappTheme,
      routerConfig: appRouter,
    );
  }

  void _initializeCallListener(WidgetRef ref) {
    try {
      final callsModel = ref.read(callsModelProvider);
      final callListener = CallListenerService();
      callListener.initialize(
        callsModel: callsModel,
        ref: ref,
        navigatorKey: ref.read(globalNavigatorKeyProvider),
      );
      print('📞 Call listener initialized');
    } catch (e) {
      print('❌ Failed to initialize call listener: $e');
    }
  }
}
