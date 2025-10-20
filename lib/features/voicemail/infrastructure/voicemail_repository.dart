import '../domain/voicemail_entity.dart';

abstract class VoicemailRepository {
  Future<List<VoicemailEntity>> fetchVoicemails();
  Future<VoicemailEntity?> getVoicemailById(String id);
}

class MockVoicemailRepository implements VoicemailRepository {
  final List<VoicemailEntity> _items = [
    VoicemailEntity(
      id: 'vm_1',
      callerName: 'Alice Johnson',
      phoneNumber: '+1 555-1010',
      receivedAt: DateTime.now().subtract(const Duration(minutes: 42)),
      duration: const Duration(seconds: 36),
      isRead: false,
      transcription: 'Hey, call me back when you can. Thanks!',
    ),
    VoicemailEntity(
      id: 'vm_2',
      callerName: 'Support Team',
      phoneNumber: '+1 555-2020',
      receivedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      duration: const Duration(seconds: 58),
      isRead: true,
      transcription: 'We tried reaching you regarding your ticket update.',
    ),
  ];

  @override
  Future<List<VoicemailEntity>> fetchVoicemails() async {
    // Simulate async fetch
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<VoicemailEntity>.unmodifiable(_items);
  }

  @override
  Future<VoicemailEntity?> getVoicemailById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}


