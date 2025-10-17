import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/call_note_entity.dart';

class NotesSheet extends ConsumerStatefulWidget {
  final String callId;
  final List<CallNoteEntity> initialNotes;

  const NotesSheet({
    super.key,
    required this.callId,
    this.initialNotes = const [],
  });

  @override
  ConsumerState<NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends ConsumerState<NotesSheet> {
  final TextEditingController _noteController = TextEditingController();
  final List<CallNoteEntity> _notes = [];
  String _selectedCategory = 'General';

  final List<String> _categories = [
    'General',
    'Price',
    'Objection',
    'Next Step',
    'Competitor',
  ];

  @override
  void initState() {
    super.initState();
    _notes.addAll(widget.initialNotes);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _addNote() {
    if (_noteController.text.trim().isNotEmpty) {
      final note = CallNoteEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        callId: widget.callId,
        content: _noteController.text.trim(),
        timestamp: DateTime.now(),
        category: _selectedCategory,
      );
      
      setState(() {
        _notes.add(note);
        _noteController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Call Notes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Category selector
          DropdownButton<String>(
            value: _selectedCategory,
            items: _categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategory = value!;
              });
            },
          ),
          const SizedBox(height: 16),
          
          // Note input
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              hintText: 'Add a note...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onSubmitted: (_) => _addNote(),
          ),
          const SizedBox(height: 8),
          
          // Add note button
          ElevatedButton(
            onPressed: _addNote,
            child: const Text('Add Note'),
          ),
          const SizedBox(height: 16),
          
          // Notes list
          Expanded(
            child: _notes.isEmpty
                ? const Center(
                    child: Text(
                      'No notes yet',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _notes.length,
                    itemBuilder: (context, index) {
                      final note = _notes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(note.content),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.category ?? 'General',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                _formatTime(note.timestamp),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _notes.removeAt(index);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
