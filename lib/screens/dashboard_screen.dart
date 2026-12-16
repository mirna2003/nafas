import 'package:flutter/material.dart';
import '../constants.dart';
import '../state.dart';
import 'login_screen.dart';

/// Therapist dashboard: overview + patient list
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final ps = appState.patients;
          final high = ps.where((p) => p.risk == 'High').length;
          return Scaffold(
            appBar: AppBar(
              title: const Text('MindPlay · Clinic Dashboard'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false),
                ),
              ],
            ),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              if (appState.crisisAlert)
                Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_rounded,
                        color: Colors.red),
                    title: Text('Crisis alert: ${appState.me.name}'),
                    subtitle: const Text(
                        'Crisis language detected in chat. Games were paused.'),
                    trailing: TextButton(
                        onPressed: appState.clearCrisis,
                        child: const Text('Acknowledge')),
                  ),
                ),
              Row(children: [
                _stat('Patients', '${ps.length}', Icons.people),
                _stat('High risk', '$high', Icons.priority_high),
                _stat(
                    'Open tasks',
                    '${ps.fold<int>(0, (a, p) => a + p.tasks.where((t) => !t.done).length)}',
                    Icons.checklist),
              ]),
              const SizedBox(height: 16),
              const Text('Patients',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              for (final p in ps)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(p.name[0])),
                    title: Text('${p.name} · ${p.age}'),
                    subtitle:
                        Text('${p.diagnosis} · last mood ${p.moods.last}/10'),
                    trailing: Chip(
                      label: Text(p.risk,
                          style: const TextStyle(color: Colors.white)),
                      backgroundColor: riskColor(p.risk),
                    ),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => PatientDetailScreen(patient: p))),
                  ),
                ),
            ]),
          );
        },
      );

  Widget _stat(String l, String v, IconData i) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Icon(i, color: kPrimary),
              Text(v,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              Text(l, style: const TextStyle(color: Colors.black54)),
            ]),
          ),
        ),
      );
}

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;
  const PatientDetailScreen({super.key, required this.patient});

  String _summary(Patient p) {
    final last = p.moods.sublist(p.moods.length > 7 ? p.moods.length - 7 : 0);
    final avg = last.reduce((a, b) => a + b) / last.length;
    final trend = last.last - last.first;
    final done = p.tasks.where((t) => t.done).length;
    return 'Average mood ${avg.toStringAsFixed(1)}/10 over the last ${last.length} check-ins '
        '(${trend > 0 ? "improving" : trend < 0 ? "declining" : "stable"}). '
        'Tasks completed: $done/${p.tasks.length}. Games played: ${p.games.length}.';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final p = patient;
          return Scaffold(
            appBar: AppBar(title: Text(p.name)),
            floatingActionButton: FloatingActionButton.extended(
              icon: const Icon(Icons.add_task),
              label: const Text('Assign task'),
              onPressed: () => _prompt(
                  context, 'Assign task', (t) => appState.assignTask(p, t)),
            ),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              Row(children: [
                Text('${p.diagnosis} · ${p.age}y',
                    style: const TextStyle(fontSize: 16)),
                const Spacer(),
                Chip(
                    label: Text('${p.risk} risk',
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: riskColor(p.risk)),
              ]),
              const SizedBox(height: 8),
              const Text('Mood trend',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: CustomPaint(painter: MoodPainter(p.moods))),
                ),
              ),
              Card(
                color: kPrimary.withOpacity(0.08),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('✨ AI summary',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(_summary(p)),
                        const SizedBox(height: 8),
                        const Text(
                            'Similar past cases (anonymized, decision support only): 3 matches with improved '
                            'outcomes after graded exposure and daily structure.',
                            style: TextStyle(color: Colors.black54)),
                      ]),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Tasks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              for (final t in p.tasks)
                ListTile(
                  dense: true,
                  leading: Icon(
                      t.done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: t.done ? Colors.green : Colors.grey),
                  title: Text(t.title),
                ),
              const Text('Games played',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Wrap(
                  spacing: 6,
                  children: [for (final g in p.games) Chip(label: Text(g))]),
              const SizedBox(height: 8),
              Row(children: [
                const Text('Private notes',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton.icon(
                    onPressed: () => _prompt(
                        context, 'Add note', (t) => appState.addNote(p, t)),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Add')),
              ]),
              for (final n in p.notes) Card(child: ListTile(title: Text(n))),
              const SizedBox(height: 80),
            ]),
          );
        },
      );

  void _prompt(BuildContext context, String title, void Function(String) onOk) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (c.text.trim().isNotEmpty) onOk(c.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) => c.dispose());
  }
}

class MoodPainter extends CustomPainter {
  final List<int> data;
  MoodPainter(this.data);
  @override
  void paint(Canvas canvas, Size size) {
    final pts = data.length > 14 ? data.sublist(data.length - 14) : data;
    if (pts.length < 2) return;
    final line = Paint()
      ..color = kPrimary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = kPrimary;
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = size.width * i / (pts.length - 1);
      final y = size.height - (pts[i] - 1) / 9 * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      canvas.drawCircle(Offset(x, y), 4, dot);
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant MoodPainter old) =>
      old.data != data || old.data.length != data.length;
}
