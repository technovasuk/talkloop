import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/voicemail_entity.dart';
import '../../infrastructure/voicemail_repository.dart';

class VoicemailDetailPage extends StatefulWidget {
  final String id;
  const VoicemailDetailPage({super.key, required this.id});

  @override
  State<VoicemailDetailPage> createState() => _VoicemailDetailPageState();
}

class _VoicemailDetailPageState extends State<VoicemailDetailPage> {
  final VoicemailRepository _repo = MockVoicemailRepository();
  Future<VoicemailEntity?>? _futureItem;

  @override
  void initState() {
    super.initState();
    _futureItem = _repo.getVoicemailById(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voicemail', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showSnack('Delete not implemented'),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _showSnack('Share not implemented'),
          ),
         /* IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),*/
        ],
      ),
      body: FutureBuilder<VoicemailEntity?>(
        future: _futureItem,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final vm = snapshot.data;
          if (vm == null) {
            return const Center(child: Text('Voicemail not found'));
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(Icons.voicemail, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(vm.callerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('${vm.phoneNumber} · ${_formatTime(vm.receivedAt)} · ${_formatDuration(vm.duration)}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Transcription', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(vm.transcription),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showSnack('Play not implemented'),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _showSnack('Call back not implemented'),
                      icon: const Icon(Icons.call),
                      label: const Text('Call back'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(time.year, time.month, time.day);
    if (date == today) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    return '${time.day}/${time.month}/${time.year}';
  }

  String _formatDuration(Duration d) {
    return '${d.inSeconds}s';
  }
}


