import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../bloc/call_session_bloc.dart';
import '../bloc/call_session_event.dart';
import '../bloc/call_session_state.dart';
import '../widgets/call_controls.dart';
import '../../domain/call_status.dart';
import '../../../notes/presentation/widgets/notes_sheet.dart';

class InCallPage extends ConsumerWidget {
  final String to;
  final int? callId;

  const InCallPage({
    super.key,
    required this.to,
    this.callId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocProvider(
      create: (context) => CallSessionBloc(ref),
      child: BlocConsumer<CallSessionBloc, CallSessionState>(
        listener: (context, state) {
          if (state.phase == CallStatus.ended || state.phase == CallStatus.failed) {
            context.go('/');
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.go('/'),
                        ),
                        const Spacer(),
                        Text(
                          state.phase.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.note_add, color: Colors.white),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) => NotesSheet(
                                callId: state.callId?.toString() ?? '0',
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  // Contact info
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey,
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          to,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.phase.name,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                        if (state.error != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${state.error}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  // Call controls
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: CallControls(
                      onMute: () {
                        if (state.callId != null) {
                          context.read<CallSessionBloc>().add(ToggleMute(state.callId!));
                        }
                      },
                      onSpeaker: () {
                        // TODO: Implement speaker toggle
                      },
                      onHold: () {
                        if (state.callId != null) {
                          if (state.phase == CallStatus.onHold) {
                            context.read<CallSessionBloc>().add(Resume(state.callId!));
                          } else {
                            context.read<CallSessionBloc>().add(Hold(state.callId!));
                          }
                        }
                      },
                      onKeypad: () {
                        // TODO: Show DTMF keypad
                      },
                      onEnd: () {
                        if (state.callId != null) {
                          context.read<CallSessionBloc>().add(End(state.callId!));
                        }
                      },
                      isMuted: state.muted,
                      isOnHold: state.phase == CallStatus.onHold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
