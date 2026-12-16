// import 'package:flutter/material.dart';
// import '../state.dart';

// class GamesScreen extends StatelessWidget {
//   const GamesScreen({super.key});
//   @override
//   Widget build(BuildContext context) => ListenableBuilder(
//         listenable: appState,
//         builder: (context, _) {
//           final pick = suggestGame(appState.me.moods.last);
//           return ListView(padding: const EdgeInsets.all(20), children: [
//             const Text('Mini-games',
//                 style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
//             const Text('Pick a world to play in',
//                 style: TextStyle(color: Colors.black54)),
//             const SizedBox(height: 12),
//             for (final g in games)
//               GameCard(game: g, badge: g.name == pick.name ? 'AI pick' : null),
//           ]);
//         },
//       );
// }

// class GameCard extends StatelessWidget {
//   final GameInfo game;
//   final String? badge;
//   const GameCard({super.key, required this.game, this.badge});
//   @override
//   Widget build(BuildContext context) => Card(
//         color: game.color.withOpacity(0.25),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(12),
//           onTap: () => Navigator.push(context,
//               MaterialPageRoute(builder: (_) => GamePlayScreen(game: game))),
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Row(children: [
//               Text(game.emoji, style: const TextStyle(fontSize: 44)),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(children: [
//                         Flexible(
//                             child: Text(game.name,
//                                 style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.w800))),
//                         if (badge != null) ...[
//                           const SizedBox(width: 8),
//                           Chip(
//                               label: Text(badge!),
//                               visualDensity: VisualDensity.compact),
//                         ]
//                       ]),
//                       Text('Why this for you: ${game.why}',
//                           style: const TextStyle(color: Colors.black87)),
//                     ]),
//               ),
//             ]),
//           ),
//         ),
//       );
// }

// class GamePlayScreen extends StatefulWidget {
//   final GameInfo game;
//   const GamePlayScreen({super.key, required this.game});
//   @override
//   State<GamePlayScreen> createState() => _GamePlayScreenState();
// }

// class _GamePlayScreenState extends State<GamePlayScreen>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _c =
//       AnimationController(vsync: this, duration: const Duration(seconds: 4))
//         ..repeat(reverse: true);
//   int _taps = 0;

//   @override
//   void dispose() {
//     _c.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final g = widget.game;
//     return Scaffold(
//       appBar: AppBar(title: Text('${g.emoji} ${g.name}')),
//       body: Center(
//         child: Column(mainAxisSize: MainAxisSize.min, children: [
//           const Text('Breathe with the circle', style: TextStyle(fontSize: 18)),
//           const SizedBox(height: 24),
//           GestureDetector(
//             onTap: () => setState(() => _taps++),
//             child: AnimatedBuilder(
//               animation: _c,
//               builder: (_, __) => Container(
//                 width: 120 + 100 * _c.value,
//                 height: 120 + 100 * _c.value,
//                 decoration: BoxDecoration(
//                     shape: BoxShape.circle, color: g.color.withOpacity(0.6)),
//                 alignment: Alignment.center,
//                 child: Text(g.emoji, style: const TextStyle(fontSize: 48)),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text('Taps: $_taps (placeholder gameplay)'),
//           const SizedBox(height: 24),
//           FilledButton(
//             onPressed: () {
//               appState.playedGame(g.name);
//               Navigator.pop(context);
//             },
//             child: const Text('Finish round'),
//           ),
//         ]),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:mindplay/features/flexibility/flex_controller.dart';
import 'package:mindplay/features/flexibility/flex_models.dart';
import 'package:mindplay/features/flexibility/flex_widgets.dart';
import 'package:mindplay/features/pose_flow_game.dart';
import '../state.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final pick = suggestGame(appState.me.moods.last);
          return ListView(padding: const EdgeInsets.all(20), children: [
            const Text('Mini-games',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const Text('Pick a world to play in',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            for (final g in games)
              GameCard(game: g, badge: g.name == pick.name ? 'AI pick' : null),
          ]);
        },
      );
}

class GameCard extends StatelessWidget {
  final GameInfo game;
  final String? badge;
  const GameCard({super.key, required this.game, this.badge});

  @override
  Widget build(BuildContext context) => Card(
        color: game.color.withOpacity(0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (game.isFlexPose) {
              final flexController = FlexibilityController(
                onSessionComplete: (SessionResult res) {
                  appState.playedGame(game.name);
                },
              );

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    body: FlexBackground(
                      child: SafeArea(
                        child: PoseFlowGame(
                          controller: flexController,
                          onExit: () => Navigator.pop(context),
                          onSwitch: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GamePlayScreen(game: game)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Text(game.emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                            child: Text(game.name,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800))),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Chip(
                              label: Text(badge!),
                              visualDensity: VisualDensity.compact),
                        ]
                      ]),
                      Text('Why this for you: ${game.why}',
                          style: const TextStyle(color: Colors.black87)),
                    ]),
              ),
            ]),
          ),
        ),
      );
}

class GamePlayScreen extends StatefulWidget {
  final GameInfo game;
  const GamePlayScreen({super.key, required this.game});
  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat(reverse: true);
  int _taps = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return Scaffold(
      appBar: AppBar(title: Text('${g.emoji} ${g.name}')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Breathe with the circle', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => setState(() => _taps++),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Container(
                width: 120 + 100 * _c.value,
                height: 120 + 100 * _c.value,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: g.color.withOpacity(0.6)),
                alignment: Alignment.center,
                child: Text(g.emoji, style: const TextStyle(fontSize: 48)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Taps: $_taps (placeholder gameplay)'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              appState.playedGame(g.name);
              Navigator.pop(context);
            },
            child: const Text('Finish round'),
          ),
        ]),
      ),
    );
  }
}
