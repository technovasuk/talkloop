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
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/call/presentation/pages/sip_account_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/domain/chat_entity.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
    GoRoute(path: '/', builder: (_, __) => const HomeTabs()),
    GoRoute(path: '/call-history', builder: (_, __) => const CallHistoryPage()),
    GoRoute(
      path: '/dial',
      builder: (context, state) {
        final number = state.uri.queryParameters['number'];
        return DialPadPage(prefilledNumber: number);
      },
    ),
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
    GoRoute(path: '/sip-account', builder: (_, __) => const SipAccountPage()),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationsPage()),
    GoRoute(path: '/chats', builder: (_, __) => const ChatListPage()),
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final chat = extra?['chat'] as ChatEntity?;
        return ChatPage(chat: chat ?? _getDefaultChat());
      },
    ),
  ],
);

ChatEntity _getDefaultChat() {
  return ChatEntity(
    id: 'default',
    name: 'Default Chat',
    lastMessage: 'Welcome to TalkLoop Chat!',
    lastMessageTime: DateTime.now(),
    unreadCount: 0,
    isGroup: false,
    participants: ['me'],
  );
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int idx = 0;
  final pages = const [CallHistoryPage(), DialerPage(), ChatListPage(), SettingsPage()];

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
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton:
          idx == 0
              ? FloatingActionButton(
                onPressed: () => context.push('/dial'),
                child: const Icon(Icons.add_ic_call),
              )
              : idx == 2
                  ? FloatingActionButton(
                      onPressed: () => context.push('/chats'),
                      child: const Icon(Icons.chat),
                    )
                  : null,
    );
  }
}
