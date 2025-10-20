import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/voicemail_entity.dart';
import '../../infrastructure/voicemail_repository.dart';

class VoicemailListPage extends StatefulWidget {
  const VoicemailListPage({super.key});

  @override
  State<VoicemailListPage> createState() => _VoicemailListPageState();
}

class _VoicemailListPageState extends State<VoicemailListPage> {
  final VoicemailRepository _repo = MockVoicemailRepository();
  late Future<List<VoicemailEntity>> _futureItems;

  @override
  void initState() {
    super.initState();
    _futureItems = _repo.fetchVoicemails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/talkloop.png',
              color: Theme.of(context).brightness == Brightness.dark ? null : Colors.white,
              height: 40,
              width: 60,
            ),
            const Text('Voicemail', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.add_ic_call),
            onPressed: () => context.push('/dial'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: FutureBuilder<List<VoicemailEntity>>(
        future: _futureItems,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No voicemails yet'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final vm = items[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: vm.isRead ? Colors.grey : Theme.of(context).primaryColor,
                  child: const Icon(Icons.voicemail, color: Colors.white),
                ),
                title: Text(
                  vm.callerName,
                  style: TextStyle(fontWeight: vm.isRead ? FontWeight.normal : FontWeight.w600),
                ),
                subtitle: Text('${vm.phoneNumber} · ${_formatTime(vm.receivedAt)} · ${_formatDuration(vm.duration)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/voicemail/${vm.id}'),
              );
            },
          );
        },
      ),
    );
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


