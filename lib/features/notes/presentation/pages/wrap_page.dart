import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../domain/call_note_entity.dart';
import '../widgets/notes_sheet.dart';

class WrapPage extends ConsumerStatefulWidget {
  final String to;
  final int callId;
  final List<CallNoteEntity> notes;

  const WrapPage({
    super.key,
    required this.to,
    required this.callId,
    this.notes = const [],
  });

  @override
  ConsumerState<WrapPage> createState() => _WrapPageState();
}

class _WrapPageState extends ConsumerState<WrapPage> {
  String _selectedOutcome = 'Connected';
  final TextEditingController _summaryController = TextEditingController();
  DateTime? _recallDate;
  TimeOfDay? _recallTime;
  bool _scheduleRecall = false;

  final List<String> _outcomes = [
    'Connected',
    'No Answer',
    'Busy',
    'Voicemail',
    'Failed',
  ];

  @override
  void dispose() {
    _summaryController.dispose();
    super.dispose();
  }

  void _selectRecallDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    
    if (date != null) {
      setState(() {
        _recallDate = date;
      });
    }
  }

  void _selectRecallTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    
    if (time != null) {
      setState(() {
        _recallTime = time;
      });
    }
  }

  void _submitWrap() {
    // TODO: Save wrap data and notes
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Call wrap saved!')),
    );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Call Wrap'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Call info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Call with ${widget.to}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Call ID: ${widget.callId}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Outcome selection
            const Text(
              'Call Outcome',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedOutcome,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Select outcome',
              ),
              items: _outcomes.map((outcome) {
                return DropdownMenuItem(
                  value: outcome,
                  child: Text(outcome),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedOutcome = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            
            // Summary
            const Text(
              'Call Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _summaryController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter call summary...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            
            // Notes section
            Row(
              children: [
                const Text(
                  'Call Notes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => NotesSheet(
                        callId: widget.callId.toString(),
                        initialNotes: widget.notes,
                      ),
                    );
                  },
                  icon: const Icon(Icons.note_add),
                  label: const Text('Add Notes'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Notes preview
            if (widget.notes.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${widget.notes.length} notes added'),
                    const SizedBox(height: 4),
                    Text(
                      widget.notes.last.content,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            
            // Recall section
            const Text(
              'Schedule Recall',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Schedule a recall'),
              value: _scheduleRecall,
              onChanged: (value) {
                setState(() {
                  _scheduleRecall = value;
                });
              },
            ),
            
            if (_scheduleRecall) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectRecallDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _recallDate != null
                            ? DateFormat('MMM dd, yyyy').format(_recallDate!)
                            : 'Select Date',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectRecallTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        _recallTime != null
                            ? _recallTime!.format(context)
                            : 'Select Time',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 32),
            
            // Submit button
            ElevatedButton(
              onPressed: _submitWrap,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Save Call Wrap'),
            ),
          ],
        ),
      ),
    );
  }
}
