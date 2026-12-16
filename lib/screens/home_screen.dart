import 'package:flutter/material.dart';
import '../state.dart';
import 'games_screen.dart';
import 'ai_chat_screen.dart';

/// Patient shell: bottom navigation (Home / Mini-games / AI Chat)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    const pages = [HomeTab(), GamesScreen(), AiChatScreen()];
    return Scaffold(
      body: SafeArea(child: pages[_i]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.sports_esports_rounded), label: 'Mini-games'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_rounded), label: 'Chat'),
        ],
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  double _mood = 5;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final me = appState.me;
          final pick = suggestGame(me.moods.last);
          return ListView(padding: const EdgeInsets.all(20), children: [
            Text('Hi ${me.name} 👋',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const Text('How are you feeling right now?',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text('Mood: ${_mood.round()}/10',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Slider(
                      value: _mood,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (v) => setState(() => _mood = v)),
                  FilledButton(
                    onPressed: () {
                      appState.logMood(_mood.round());
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text('Mood saved. Your therapist can see it.')));
                    },
                    child: const Text('Check in'),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            const Text("Today's Quest",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            if (me.tasks.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(8), child: Text('No tasks yet.')),
            for (final t in me.tasks)
              Card(
                child: CheckboxListTile(
                  value: t.done,
                  onChanged: (_) => appState.toggleTask(t),
                  title: Text(t.title,
                      style: TextStyle(
                          decoration:
                              t.done ? TextDecoration.lineThrough : null)),
                  subtitle: const Text('Assigned by your therapist'),
                ),
              ),
            const SizedBox(height: 16),
            const Text('Picked for you',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            GameCard(game: pick, badge: 'AI pick'),
          ]);
        },
      );
}
// import 'package:flutter/material.dart';
// import '../state.dart';
// import '../features/flexibility/flex_models.dart';

// import 'ai_chat_screen.dart';
// import 'dashboard_screen.dart' show MoodPainter;
// import 'games_screen.dart';
// import 'login_screen.dart';
// import 'track_page.dart';


// /// Patient app shell: Home (F Track / N Track) · Progress · Rewards · Profile
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _i = 0;
//   static const _items = [
//     (Icons.home_rounded, 'Home'),
//     (Icons.bar_chart_rounded, 'Progress'),
//     (Icons.star_border_rounded, 'Rewards'),
//     (Icons.person_outline_rounded, 'Profile'),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final pages = [const TracksTab(), const ProgressTab(), const RewardsTab(), const ProfileTab()];
//     return Scaffold(
//       backgroundColor: kTrackBg1,
//       body: Container(
//         decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kTrackBg1, kTrackBg2])),
//         child: _i == 0 ? pages[0] : SafeArea(child: pages[_i]),
//       ),
//       bottomNavigationBar: Container(
//         decoration: BoxDecoration(color: const Color(0xFF120D2E), border: Border(top: BorderSide(color: Colors.white.withOpacity(.08)))),
//         child: SafeArea(
//           top: false,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
//               for (var k = 0; k < _items.length; k++)
//                 GestureDetector(
//                   behavior: HitTestBehavior.opaque,
//                   onTap: () => setState(() => _i = k),
//                   child: SizedBox(
//                     width: 72,
//                     child: Column(mainAxisSize: MainAxisSize.min, children: [
//                       Icon(_items[k].$1, size: 28, color: _i == k ? kTrackPurple : kTrackMuted, shadows: _i == k ? const [Shadow(color: kTrackPurple, blurRadius: 12)] : null),
//                       const SizedBox(height: 2),
//                       Text(_items[k].$2, style: TextStyle(fontSize: 11.5, fontWeight: _i == k ? FontWeight.w700 : FontWeight.w400, color: _i == k ? Colors.white : kTrackMuted)),
//                     ]),
//                   ),
//                 ),
//             ]),
//           ),
//         ),
//       ),
//     );
//   }
// }

// Route<T> _page<T>(Widget child) => MaterialPageRoute<T>(builder: (_) => child);

// // ======================= HOME: F Track / N Track =======================
// class TracksTab extends StatefulWidget {
//   const TracksTab({super.key});
//   @override
//   State<TracksTab> createState() => _TracksTabState();
// }

// class _TracksTabState extends State<TracksTab> {
//   final _pc = PageController();
//   int _page = 0;
//   int _glasses = 5;
//   bool _mealLogged = false;

//   @override
//   void dispose() {
//     _pc.dispose();
//     super.dispose();
//   }

//   void _toPage(int p) => _pc.animateToPage(p, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);

//   @override
//   Widget build(BuildContext context) => ListenableBuilder(
//         listenable: Listenable.merge([appState, flexibilityController]),
//         builder: (context, _) => PageView(
//           controller: _pc,
//           onPageChanged: (p) => setState(() => _page = p),
//           children: [_fTrack(context), _nTrack(context)],
//         ),
//       );

//   Widget _fTrack(BuildContext context) {
//     final fc = flexibilityController;
//     final poseReps = fc.history.where((r) => r.gameType == FlexGame.pose).fold<int>(0, (a, r) => a + r.completedUnits);
//     final ft = fc.activeTask != null && !fc.taskDone ? fc.activeTask : null;
//     final tasks = <TrackTask>[
//       if (ft != null)
//         TrackTask('Complete ${ft.targetUnits} ${ft.game == FlexGame.breath ? 'breathing cycles' : 'flexibility reps'}', onStart: () => openFlexibility(context, startWith: ft.game)),
//       for (final t in appState.me.tasks) TrackTask(t.title, done: t.done, onStart: () => appState.toggleTask(t)),
//     ];
//     return TrackPage(
//       page: 0,
//       pageCount: 2,
//       name: 'F Track',
//       title: 'Flexibility & Breath',
//       tagline: 'Move. Breathe. Feel better.',
//       hero: const MeditationHero(),
//       cardIcon: Icons.sports_esports_rounded,
//       cardIconColors: const [Color(0xFF9B7BFF), Color(0xFF7C5CFF)],
//       cardTitle: 'Mini-Games',
//       cardSub: 'Fun ways to improve\nflexibility & breathing',
//       onCard: () => openFlexibility(context),
//       progressTitle: 'Your Progress',
//       progressValue: (12 + poseReps).clamp(0, 20),
//       progressMax: 20,
//       progressUnit: 'reps',
//       accent: kTrackPurple,
//       tipTag: 'AI Coach Suggestion',
//       tipText: 'Try 4 slow breaths before your next session.',
//       tipEmoji: '🐱',
//       tipColors: const [Color(0xFFFFC38A), Color(0xFFE08A4C)],
//       onTip: () => Navigator.push(context, _page(Scaffold(appBar: AppBar(title: const Text('AI Coach')), body: const SafeArea(child: AiChatScreen())))),
//       tasks: tasks,
//       onBack: () => Navigator.of(context).maybePop(),
//     );
//   }

//   Widget _nTrack(BuildContext context) => TrackPage(
//         page: 1,
//         pageCount: 2,
//         name: 'N Track',
//         title: 'Nutrition',
//         tagline: 'Eat well. Feel energized.',
//         hero: const BowlHero(),
//         cardIcon: Icons.restaurant_rounded,
//         cardIconColors: const [Color(0xFF5EE0B0), Color(0xFF2FBF8F)],
//         cardTitle: 'Balanced Plate Builder',
//         cardSub: 'Create your perfect\nbalanced meal',
//         onCard: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plate Builder is coming soon'))),
//         progressTitle: 'Hydration Progress',
//         progressValue: _glasses,
//         progressMax: 8,
//         progressUnit: 'glasses',
//         accent: const Color(0xFF5AA9FF),
//         onProgressTap: () => setState(() => _glasses = _glasses >= 8 ? 8 : _glasses + 1), // tap = +1 glass
//         tipTag: 'Smart Swap',
//         tipText: 'Try replacing white rice with quinoa.',
//         tipEmoji: '🥗',
//         tipColors: const [Color(0xFFBFE3A0), Color(0xFF6DB04A)],
//         onTip: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quinoa adds fiber and protein.'))),
//         tasks: [TrackTask('Log your meals today', done: _mealLogged, onStart: () => setState(() => _mealLogged = true))],
//         onBack: () => _toPage(0),
//       );
// }

// // ======================= PROGRESS =======================
// class ProgressTab extends StatefulWidget {
//   const ProgressTab({super.key});
//   @override
//   State<ProgressTab> createState() => _ProgressTabState();
// }

// class _ProgressTabState extends State<ProgressTab> {
//   double _mood = 5;
//   @override
//   Widget build(BuildContext context) => ListenableBuilder(
//         listenable: appState,
//         builder: (context, _) {
//           final me = appState.me;
//           return ListView(padding: const EdgeInsets.all(20), children: [
//             const Text('Progress', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 4),
//             Text('Hi ${me.name}, how are you feeling right now?', style: const TextStyle(color: Colors.white70)),
//             const SizedBox(height: 16),
//             TrackGlass(
//               child: Column(children: [
//                 Text('Mood: ${_mood.round()}/10', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
//                 Slider(value: _mood, min: 1, max: 10, divisions: 9, activeColor: kTrackPurple, onChanged: (v) => setState(() => _mood = v)),
//                 FilledButton(
//                   style: FilledButton.styleFrom(backgroundColor: kTrackPurple),
//                   onPressed: () {
//                     appState.logMood(_mood.round());
//                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mood saved. Your therapist can see it.')));
//                   },
//                   child: const Text('Check in'),
//                 ),
//               ]),
//             ),
//             const SizedBox(height: 14),
//             TrackGlass(
//               child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                 const Text('Mood trend', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 10),
//                 SizedBox(height: 140, width: double.infinity, child: CustomPaint(painter: MoodPainter(me.moods))),
//               ]),
//             ),
//             const SizedBox(height: 14),
//             TrackGlass(
//               child: Row(children: [
//                 const Icon(Icons.sports_esports_rounded, color: kTrackPurple),
//                 const SizedBox(width: 12),
//                 Text('${me.games.length} games played', style: const TextStyle(color: Colors.white, fontSize: 16)),
//               ]),
//             ),
//           ]);
//         },
//       );
// }

// // ======================= REWARDS =======================
// class RewardsTab extends StatelessWidget {
//   const RewardsTab({super.key});
//   @override
//   Widget build(BuildContext context) => ListenableBuilder(
//         listenable: Listenable.merge([appState, flexibilityController]),
//         builder: (context, _) {
//           final fc = flexibilityController;
//           bool did(FlexGame g) => fc.history.any((r) => r.gameType == g);
//           Widget badge(IconData i, String l, bool on) => Expanded(
//                 child: TrackGlass(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   child: Column(children: [
//                     Icon(i, size: 34, color: on ? const Color(0xFFF6C560) : Colors.white24),
//                     const SizedBox(height: 6),
//                     Text(l, textAlign: TextAlign.center, style: TextStyle(color: on ? Colors.white : Colors.white38, fontSize: 12)),
//                   ]),
//                 ),
//               );
//           return ListView(padding: const EdgeInsets.all(20), children: [
//             const Text('Rewards', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 16),
//             TrackGlass(
//               child: Row(children: [
//                 Text('${fc.totalXp} XP', style: const TextStyle(color: Color(0xFFF6C560), fontSize: 30, fontWeight: FontWeight.w800)),
//                 const Spacer(),
//                 Flexible(child: Text(fc.levelTitle, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white70))),
//               ]),
//             ),
//             const SizedBox(height: 14),
//             Row(children: [
//               badge(Icons.workspace_premium_rounded, 'Flexibility Badge', did(FlexGame.pose)),
//               const SizedBox(width: 10),
//               badge(Icons.air_rounded, 'Breath Badge', did(FlexGame.breath)),
//               const SizedBox(width: 10),
//               badge(Icons.flag_rounded, 'First Quest', appState.me.tasks.any((t) => t.done)),
//             ]),
//             const SizedBox(height: 18),
//             FilledButton.icon(
//               style: FilledButton.styleFrom(backgroundColor: kTrackPurple, padding: const EdgeInsets.symmetric(vertical: 14)),
//               onPressed: () => Navigator.push(context, _page(Scaffold(appBar: AppBar(title: const Text('All mini-games')), body: const GamesScreen()))),
//               icon: const Icon(Icons.sports_esports_rounded),
//               label: const Text('Explore all mini-games'),
//             ),
//           ]);
//         },
//       );
// }

// // ======================= PROFILE =======================
// class ProfileTab extends StatelessWidget {
//   const ProfileTab({super.key});
//   @override
//   Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
//         const SizedBox(height: 20),
//         Center(child: CircleAvatar(radius: 44, backgroundColor: kTrackPurple, child: Text(appState.me.name[0], style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700)))),
//         const SizedBox(height: 12),
//         Center(child: Text(appState.me.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700))),
//         const Center(child: Text('Patient • invited by your therapist', style: TextStyle(color: Colors.white60))),
//         const SizedBox(height: 28),
//         OutlinedButton.icon(
//           style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 14)),
//           onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
//           icon: const Icon(Icons.logout),
//           label: const Text('Log out'),
//         ),
//       ]);
// }