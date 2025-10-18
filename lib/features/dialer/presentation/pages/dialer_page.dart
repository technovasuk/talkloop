import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/lead_entity.dart';
import '../../domain/campaign_entity.dart';
import '../../domain/dialer_session_entity.dart';
import '../../domain/call_outcome_entity.dart';

class DialerPage extends ConsumerStatefulWidget {
  const DialerPage({super.key});

  @override
  ConsumerState<DialerPage> createState() => _DialerPageState();
}

class _DialerPageState extends ConsumerState<DialerPage> {
  DialerSessionEntity? _currentSession;
  bool _isDialing = false;
  bool _isPaused = false;
  int _pacingCountdown = 0;

  // Sample data for demonstration
  final List<LeadEntity> _sampleLeads = [
    LeadEntity(
      id: '1',
      name: 'John Doe',
      phone: '+1234567890',
      company: 'Acme Corp',
    ),
    LeadEntity(
      id: '2',
      name: 'Jane Smith',
      phone: '+1234567891',
      company: 'Tech Inc',
    ),
    LeadEntity(
      id: '3',
      name: 'Bob Johnson',
      phone: '+1234567892',
      company: 'Sales Co',
    ),
  ];

  final CampaignEntity _sampleCampaign = CampaignEntity(
    id: '1',
    name: 'Q4 Sales Campaign',
    description: 'Outbound sales calls for Q4',
    leadIds: ['1', '2', '3'],
    pacingSec: 30,
    isActive: true,
    createdAt: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _initializeSession();
  }

  void _initializeSession() {
    setState(() {
      _currentSession = DialerSessionEntity(
        id: 'session_1',
        campaignId: _sampleCampaign.id,
        campaign: _sampleCampaign,
        currentLeadIndex: 0,
        leads: _sampleLeads,
        startTime: DateTime.now(),
      );
    });
  }

  void _startDialing() {
    setState(() {
      _isDialing = true;
      _isPaused = false;
    });
    _dialNextLead();
  }

  void _pauseDialing() {
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeDialing() {
    setState(() {
      _isPaused = false;
    });
    _dialNextLead();
  }

  void _stopDialing() {
    setState(() {
      _isDialing = false;
      _isPaused = false;
      _pacingCountdown = 0;
    });
  }

  void _dialNextLead() {
    if (_currentSession == null || _isPaused) return;

    final currentLead = _currentSession!.currentLead;
    if (currentLead == null) {
      _stopDialing();
      return;
    }

    // Navigate to dial pad with the lead's number
    context.push('/dial', extra: {'prefilled': currentLead.phone});
  }

  void _recordOutcome(String outcome) {
    if (_currentSession == null) return;

    // TODO: Record the outcome
    // print('Recorded outcome: $outcome for lead ${_currentSession!.currentLead?.name}');

    // Move to next lead
    setState(() {
      _currentSession = DialerSessionEntity(
        id: _currentSession!.id,
        campaignId: _currentSession!.campaignId,
        campaign: _currentSession!.campaign,
        currentLeadIndex: _currentSession!.currentLeadIndex + 1,
        leads: _currentSession!.leads,
        isActive: _currentSession!.isActive,
        startTime: _currentSession!.startTime,
        endTime: _currentSession!.endTime,
        totalCalls: _currentSession!.totalCalls + 1,
        connectedCalls:
            _currentSession!.connectedCalls + (outcome == 'Connected' ? 1 : 0),
        successfulCalls:
            _currentSession!.successfulCalls + (outcome == 'Connected' ? 1 : 0),
      );
    });

    // Start pacing countdown
    _startPacingCountdown();
  }

  void _startPacingCountdown() {
    setState(() {
      _pacingCountdown = _currentSession?.campaign.pacingSec ?? 30;
    });

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _pacingCountdown--;
        });
        return _pacingCountdown > 0 && _isDialing && !_isPaused;
      }
      return false;
    }).then((_) {
      if (_isDialing && !_isPaused && mounted) {
        _dialNextLead();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLead = _currentSession?.currentLead;
    final progress =
        _currentSession != null
            ? (_currentSession!.currentLeadIndex /
                _currentSession!.leads.length)
            : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Power Dialer'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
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
         /* IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/settings');
            },
          ),*/
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campaign info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _sampleCampaign.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(_sampleCampaign.description),
                    const SizedBox(height: 8),
                    Text('Pacing: ${_sampleCampaign.pacingSec}s between calls'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Progress
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress: ${_currentSession?.currentLeadIndex ?? 0}/${_currentSession?.leads.length ?? 0}',
                        ),
                        Text('${(progress * 100).toInt()}%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total: ${_currentSession?.totalCalls ?? 0}'),
                        Text(
                          'Connected: ${_currentSession?.connectedCalls ?? 0}',
                        ),
                        Text(
                          'Success: ${_currentSession?.successfulCalls ?? 0}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Current lead
            if (currentLead != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Next Lead',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Name: ${currentLead.name}'),
                      Text('Phone: ${currentLead.phone}'),
                      if (currentLead.company != null)
                        Text('Company: ${currentLead.company}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Pacing countdown
            if (_pacingCountdown > 0) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Pacing...'),
                      const SizedBox(height: 8),
                      Text(
                        '$_pacingCountdown',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Controls
            Row(
              children: [
                if (!_isDialing) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _startDialing,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start'),
                    ),
                  ),
                ] else ...[
                  if (_isPaused) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _resumeDialing,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Resume'),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pauseDialing,
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _stopDialing,
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Quick outcome buttons
            if (_isDialing && !_isPaused) ...[
              const Text(
                'Quick Outcomes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children:
                    CallOutcomeEntity.outcomes.map((outcome) {
                      return ElevatedButton(
                        onPressed: () => _recordOutcome(outcome),
                        child: Text(outcome),
                      );
                    }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
