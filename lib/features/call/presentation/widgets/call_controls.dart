import 'package:flutter/material.dart';

class CallControls extends StatelessWidget {
  final VoidCallback onMute;
  final VoidCallback onSpeaker;
  final VoidCallback onHold;
  final VoidCallback onKeypad;
  final VoidCallback onEnd;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isOnHold;

  const CallControls({
    super.key,
    required this.onMute,
    required this.onSpeaker,
    required this.onHold,
    required this.onKeypad,
    required this.onEnd,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isOnHold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 24,
      runSpacing: 24,
      children: [
        _roundButton(
          icon: isMuted ? Icons.mic_off : Icons.mic,
          onTap: onMute,
          color: isMuted ? Colors.red : Colors.grey,
        ),
        _roundButton(
          icon: isSpeakerOn ? Icons.volume_up : Icons.volume_down,
          onTap: onSpeaker,
          color: isSpeakerOn ? Colors.blue : Colors.grey,
        ),
        _roundButton(
          icon: isOnHold ? Icons.play_circle : Icons.pause_circle,
          onTap: onHold,
          color: Colors.grey,
        ),
        _roundButton(
          icon: Icons.dialpad,
          onTap: onKeypad,
          color: Colors.grey,
        ),
        _roundButton(
          icon: Icons.call_end,
          onTap: onEnd,
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: CircleAvatar(
        radius: 28,
        backgroundColor: color,
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
