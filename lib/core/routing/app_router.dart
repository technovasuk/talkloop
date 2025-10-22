import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/application/auth_guard.dart';
import '../../features/call/presentation/pages/call_history_page.dart';
import '../../features/call/presentation/pages/dial_pad_page.dart';
import '../../features/call/presentation/pages/in_call_page.dart';
import '../../features/call/presentation/pages/incoming_call_page.dart';
import '../../features/notes/presentation/pages/wrap_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/contacts/presentation/pages/contacts_page.dart';
import '../../features/call/presentation/pages/sip_account_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/domain/chat_entity.dart';
import '../../features/voicemail/presentation/pages/voicemail_list_page.dart';
import '../../features/voicemail/presentation/pages/voicemail_detail_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../shared/widgets/country_code_picker.dart';

// Global navigator key for navigation from background
final globalNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: globalNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
    GoRoute(
      path: '/otp-verification',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return OtpVerificationPage(
          phoneNumber: extra?['phoneNumber'] ?? '',
          countryCode: extra?['countryCode'] ?? '',
          country: extra?['country'] as Country? ?? const Country(
            name: 'United States',
            code: 'US',
            dialCode: '+1',
            flag: '🇺🇸',
          ),
        );
      },
    ),
    GoRoute(
      path: '/',
      builder: (_, __) => const AuthGuard(child: HomeTabs()),
    ),
    GoRoute(
      path: '/call-history',
      builder: (_, __) => const AuthGuard(child: CallHistoryPage()),
    ),
    GoRoute(
      path: '/dial',
      builder: (context, state) {
        final number = state.uri.queryParameters['number'];
        return AuthGuard(child: DialPadPage(prefilledNumber: number));
      },
    ),
    GoRoute(
      path: '/in-call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return AuthGuard(
          child: InCallPage(to: extra?['to'] ?? '', callId: extra?['callId']),
        );
      },
    ),
    GoRoute(
      path: '/incoming-call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return AuthGuard(
          child: IncomingCallPage(
            from: extra?['from'] ?? '',
            callId: extra?['callId'] ?? 0,
          ),
        );
      },
    ),
    GoRoute(
      path: '/wrap',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return AuthGuard(
          child: WrapPage(
            to: extra?['to'] ?? '',
            callId: extra?['callId'] ?? 0,
            notes: extra?['notes'] ?? [],
          ),
        );
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (_, __) => const AuthGuard(child: SettingsPage()),
    ),
    GoRoute(
      path: '/sip-account',
      builder: (_, __) => const AuthGuard(child: SipAccountPage()),
    ),
    GoRoute(
      path: '/contacts',
      builder: (_, __) => const AuthGuard(child: ContactsPage()),
    ),
    GoRoute(
      path: '/chats',
      builder: (_, __) => const AuthGuard(child: ChatListPage()),
    ),
    GoRoute(
      path: '/voicemail',
      builder: (_, __) => const AuthGuard(child: VoicemailListPage()),
    ),
    GoRoute(
      path: '/voicemail/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return AuthGuard(child: VoicemailDetailPage(id: id));
      },
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final chat = extra?['chat'] as ChatEntity?;
        return AuthGuard(
          child: ChatPage(chat: chat ?? _getDefaultChat()),
        );
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (_, __) => const AuthGuard(child: NotificationsPage()),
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
  final pages = const [CallHistoryPage(),ChatListPage(), ContactsPage(), VoicemailListPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations:  [
          NavigationDestination(icon: Icon(Icons.call_outlined), label: 'Calls'),
          NavigationDestination(icon: Icon(Icons.message_outlined), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.contact_page_outlined), label: 'Contacts'),
          NavigationDestination(icon: Icon(Icons.voicemail_outlined), label: 'Voicemail'),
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
                      onPressed: () => context.push('/dial'),
                      child: const Icon(Icons.add_ic_call),
                    )
                  : null,
    );
  }
}
