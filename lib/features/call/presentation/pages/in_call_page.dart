import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../bloc/call_session_bloc.dart';
import '../bloc/call_session_event.dart';
import '../bloc/call_session_state.dart';
import '../widgets/call_controls.dart';
import '../../domain/call_status.dart';
import '../../infrastructure/call_history_repository.dart';
import '../../../notes/presentation/widgets/notes_sheet.dart';

class InCallPage extends ConsumerWidget {
  final String to;
  final int? callId;

  const InCallPage({super.key, required this.to, this.callId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocProvider(
      create: (context) {
        final bloc = CallSessionBloc(ref, CallHistoryRepository());
        // Start the call immediately when the bloc is created
        Future.microtask(() {
          bloc.add(StartCall(to));
        });
        return bloc;
      },
      child: _InCallPageContent(to: to, callId: callId),
    );
  }
}

class _InCallPageContent extends ConsumerStatefulWidget {
  final String to;
  final int? callId;

  const _InCallPageContent({required this.to, this.callId});

  @override
  ConsumerState<_InCallPageContent> createState() => _InCallPageContentState();
}

class _InCallPageContentState extends ConsumerState<_InCallPageContent> {
  bool _errorDialogShown = false;

  @override
  void initState() {
    super.initState();
    // Reset error dialog flag when widget is created
    // _errorDialogShown = false;
  }

  @override
  void dispose() {
    // No cleanup needed since bloc handles its own lifecycle

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CallSessionBloc, CallSessionState>(
      listener: (context, state) async {
        if (state.phase == CallStatus.ended) {
          context.go('/');
        } else if (state.phase == CallStatus.failed && !_errorDialogShown && mounted) {
          _showErrorDialog(context, state.error ?? 'Call failed');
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
                            builder:
                                (context) => NotesSheet(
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
                        widget.to,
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
                      // Debug info
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade800,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Debug Info',
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Call ID: ${state.callId ?? 'None'}',
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              'State: ${state.phase.name}',
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              'Muted: ${state.muted}',
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              'Speaker: ${state.speakerOn}',
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Call controls
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: CallControls(
                    onMute: () {
                      if (state.callId != null) {
                        context.read<CallSessionBloc>().add(
                          ToggleMute(state.callId!),
                        );
                      }
                    },
                    onSpeaker: () {
                      if (state.callId != null) {
                        context.read<CallSessionBloc>().add(
                          ToggleSpeaker(state.callId!),
                        );
                      }
                    },
                    onHold: () {
                      if (state.callId != null) {
                        if (state.phase == CallStatus.onHold) {
                          context.read<CallSessionBloc>().add(
                            Resume(state.callId!),
                          );
                        } else {
                          context.read<CallSessionBloc>().add(
                            Hold(state.callId!),
                          );
                        }
                      }
                    },
                    onKeypad: () {
                      _showDtmfKeypad(context, state);
                    },
                    onEnd: () {
                      if (state.callId != null) {
                        context.read<CallSessionBloc>().add(End(state.callId!));
                      }
                    },
                    isMuted: state.muted,
                    isSpeakerOn: state.speakerOn,
                    isOnHold: state.phase == CallStatus.onHold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDtmfKeypad(BuildContext context, CallSessionState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'DTMF Keypad',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.2,
                  children:
                      [
                            '1',
                            '2',
                            '3',
                            '4',
                            '5',
                            '6',
                            '7',
                            '8',
                            '9',
                            '*',
                            '0',
                            '#',
                          ]
                          .map(
                            (digit) => _buildDtmfButton(context, digit, state),
                          )
                          .toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildDtmfButton(
    BuildContext context,
    String digit,
    CallSessionState state,
  ) {
    return InkWell(
      onTap: () {
        if (state.callId != null) {
          context.read<CallSessionBloc>().add(SendDtmf(state.callId!, digit));
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String errorMessage) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        bool isSipConfigError =
            errorMessage.toLowerCase().contains('sip account') ||
            errorMessage.toLowerCase().contains('sip authentication');

        return AlertDialog(
          backgroundColor: Colors.grey.shade900,
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 8),
              Text('Call Failed', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(errorMessage, style: const TextStyle(color: Colors.white70)),
              if (isSipConfigError) ...[
                const SizedBox(height: 12),
                const Text(
                  'Please configure your SIP account in Settings to make calls.',
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (isSipConfigError)
              TextButton(
                onPressed: () {
                  _errorDialogShown = true;
                  Navigator.of(context).pop(); // Close dialog
                  if (mounted) {
                    context.go('/');
                    context.push('/settings'); // Navigate to settings
                  }
                },
                child: const Text(
                  'Settings',
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                if (mounted) {
                  context.go('/'); // Navigate to main screen
                }
              },
              child: const Text('OK', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }
}
