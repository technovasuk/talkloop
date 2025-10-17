import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/call/presentation/pages/call_history_page.dart';
import '../../features/call/presentation/pages/dial_pad_page.dart';
import '../../features/call/presentation/pages/in_call_page.dart';
import '../../features/call/presentation/pages/incoming_call_page.dart';
import '../../features/dialer/presentation/pages/dialer_page.dart';
import '../../features/notes/presentation/pages/wrap_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
    GoRoute(path: '/', builder: (_, __) => const HomeTabs()),
    GoRoute(path: '/call-history', builder: (_, __) => const CallHistoryPage()),
    GoRoute(path: '/dial', builder: (_, __) => const DialPadPage()),
    GoRoute(
      path: '/in-call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return InCallPage(to: extra?['to'] ?? '', callId: extra?['callId']);
      },
    ),
    GoRoute(
      path: '/incoming-call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return IncomingCallPage(
          from: extra?['from'] ?? '',
          callId: extra?['callId'] ?? 0,
        );
      },
    ),
    GoRoute(
      path: '/wrap',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return WrapPage(
          to: extra?['to'] ?? '',
          callId: extra?['callId'] ?? 0,
          notes: extra?['notes'] ?? [],
        );
      },
    ),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
  ],
);

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int idx = 0;
  final pages = const [CallHistoryPage(), DialerPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.call), label: 'Calls'),
          NavigationDestination(icon: Icon(Icons.speed), label: 'Dialer'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton:
          idx == 0
              ? FloatingActionButton(
                onPressed: () => context.push('/dial'),
                child: const Icon(Icons.add_ic_call),
              )
              : null,
    );
  }
}
