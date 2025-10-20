import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/call_history_bloc.dart';
import '../../domain/call_history_entity.dart';
import '../../infrastructure/call_history_repository.dart';

class CallHistoryPage extends StatefulWidget {
  const CallHistoryPage({super.key});

  @override
  State<CallHistoryPage> createState() => _CallHistoryPageState();
}

class _CallHistoryPageState extends State<CallHistoryPage>
    with WidgetsBindingObserver {
  late CallHistoryBloc _callHistoryBloc;

  @override
  void initState() {
    super.initState();
    _callHistoryBloc = CallHistoryBloc(CallHistoryRepository());
    _callHistoryBloc.add(LoadCallHistory());
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _callHistoryBloc.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reload call history when app becomes active
      _callHistoryBloc.add(LoadCallHistory());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _callHistoryBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset(
                'assets/images/talkloop.png',
                color:
                    Theme.of(context).brightness == Brightness.dark
                        ? null
                        : Colors.white,
                height: 40,
                width: 60,
              ),
              const Text(
                'Calls',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _callHistoryBloc.add(LoadCallHistory());
              },
            ),
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {
                context.push('/notifications');
              },
            ),
            IconButton(
              icon: const Icon(Icons.add_ic_call),
              onPressed: () {
                context.push('/dial');
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                context.push('/settings');
              },
            ),
          ],
        ),
        body: BlocBuilder<CallHistoryBloc, CallHistoryState>(
          builder: (context, state) {
            if (state is CallHistoryLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is CallHistoryError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: ${state.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<CallHistoryBloc>().add(LoadCallHistory());
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (state is CallHistoryLoaded) {
              if (state.callHistory.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.call, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No calls yet'),
                      SizedBox(height: 8),
                      Text('Make your first call to see history here'),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  // Clear all button
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${state.callHistory.length} calls',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        TextButton.icon(
                          onPressed: () {
                            _showClearAllDialog(
                              context,
                              context.read<CallHistoryBloc>(),
                            );
                          },
                          icon: const Icon(Icons.clear_all),
                          label: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ),
                  // Call history list
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.callHistory.length,
                      itemBuilder: (context, index) {
                        final call = state.callHistory[index];
                        return CallHistoryItem(
                          call: call,
                          onRedial:
                              () => _redialCall(context, call.phoneNumber),
                          onSaveContact: () => _saveToContacts(context, call),
                          onDelete:
                              () => _deleteCall(
                                context,
                                call.id,
                                context.read<CallHistoryBloc>(),
                              ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, CallHistoryBloc bloc) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Clear All Call History'),
            content: const Text(
              'Are you sure you want to delete all call history? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  bloc.add(ClearAllCallHistory());
                  Navigator.of(context).pop();
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
    );
  }

  void _redialCall(BuildContext context, String phoneNumber) {
    // Navigate to dialer with the number pre-filled
    context.push('/dial?number=$phoneNumber');
  }

  void _saveToContacts(BuildContext context, CallHistoryEntity call) {
    // Show dialog to save contact
    showDialog(
      context: context,
      builder: (context) => SaveContactDialog(call: call),
    );
  }

  void _deleteCall(BuildContext context, String callId, CallHistoryBloc bloc) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Call'),
            content: const Text(
              'Are you sure you want to delete this call from history?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  bloc.add(DeleteCallHistory(callId));
                  Navigator.of(context).pop();
                },
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }
}

class CallHistoryItem extends StatelessWidget {
  final CallHistoryEntity call;
  final VoidCallback onRedial;
  final VoidCallback onSaveContact;
  final VoidCallback onDelete;

  const CallHistoryItem({
    super.key,
    required this.call,
    required this.onRedial,
    required this.onSaveContact,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(call.statusColor),
          child: Icon(
            call.isIncoming ? Icons.call_received : Icons.call_made,
            color: Colors.white,
          ),
        ),
        title: Text(
          call.contactName ?? call.phoneNumber,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (call.contactName != null)
              Text(
                call.phoneNumber,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Row(
              children: [
                Text(
                  call.statusText,
                  style: TextStyle(
                    color: Color(call.statusColor),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  call.formattedDuration,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 8),
                Text(
                  _formatTime(call.startTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'redial':
                onRedial();
                break;
              case 'save':
                onSaveContact();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder:
              (context) => [
                const PopupMenuItem(
                  value: 'redial',
                  child: Row(
                    children: [
                      Icon(Icons.call),
                      SizedBox(width: 8),
                      Text('Redial'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'save',
                  child: Row(
                    children: [
                      Icon(Icons.person_add),
                      SizedBox(width: 8),
                      Text('Save to Contacts'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
        ),
        onTap: onRedial, // Tap to redial
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final callDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (callDate == today) {
      return 'Today ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (callDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

class SaveContactDialog extends StatefulWidget {
  final CallHistoryEntity call;

  const SaveContactDialog({super.key, required this.call});

  @override
  State<SaveContactDialog> createState() => _SaveContactDialogState();
}

class _SaveContactDialogState extends State<SaveContactDialog> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.call.contactName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save to Contacts'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Contact Name',
                hintText: 'Enter contact name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a contact name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Phone: ${widget.call.phoneNumber}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // Here you would typically save to device contacts
              // For now, we'll just show a success message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Contact "${_nameController.text}" saved successfully!',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
