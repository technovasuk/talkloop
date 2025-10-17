
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/theme.dart';
import 'core/routing/app_router.dart';
import 'core/analytics/analytics_service.dart';
import 'features/call/infrastructure/siprix_adapter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize analytics
  final analytics = AnalyticsService();
  await analytics.initialize();
  
  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize Siprix once
    ref.read(siprixInitProvider);
    return MaterialApp.router(
      title: 'SIP Audio',
      theme: lightWhatsappTheme,
      darkTheme: darkWhatsappTheme,
      routerConfig: appRouter,
    );
  }
}
