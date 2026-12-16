import 'package:flutter/material.dart';
import '../constants.dart';
import '../state.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});
  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _ctl = TextEditingController();
  final List<(bool, String)> _msgs = [
    (false, "Hey, I'm here. What's on your mind today?")
  ];
  static const _crisis = [
    'suicide',
    'kill myself',
    'end my life',
    'hurt myself',
    'أنتحر',
    'انتحر',
    'اقتل نفسي',
    'أقتل نفسي',
    'عايز أموت',
    'أؤذي نفسي'
  ];

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _send(String t) {
    t = t.trim();
    if (t.isEmpty) return;
    final lower = t.toLowerCase();
    setState(() => _msgs.add((true, t)));
    _ctl.clear();
    if (_crisis.any((k) => lower.contains(k))) {
      appState.raiseCrisis();
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.favorite, color: Colors.red),
          title: const Text('You are not alone'),
          content: const Text(
              'Games are paused. Your therapist has been notified.\n\nIf you are in danger, please contact your local emergency number now or reach out to someone you trust.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('I understand'))
          ],
        ),
      );
      return;
    }
    setState(() => _msgs.add((
          false,
          'Thank you for sharing that. Want to try a short exercise or a calming game?'
        )));
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            for (final m in _msgs)
              Align(
                alignment: m.$1 ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 280),
                  decoration: BoxDecoration(
                      color: m.$1 ? kPrimary : Colors.white,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text(m.$2,
                      style: TextStyle(
                          color: m.$1 ? Colors.white : Colors.black87)),
                ),
              ),
          ]),
        ),
        Wrap(spacing: 8, children: [
          for (final c in ['I feel anxious', 'I feel angry', 'I am tired'])
            ActionChip(label: Text(c), onPressed: () => _send(c)),
        ]),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctl,
                onSubmitted: _send,
                decoration: const InputDecoration(
                    hintText: 'Type here...', border: OutlineInputBorder()),
              ),
            ),
            IconButton(
                onPressed: () => _send(_ctl.text),
                icon: const Icon(Icons.send)),
          ]),
        ),
      ]);
}
