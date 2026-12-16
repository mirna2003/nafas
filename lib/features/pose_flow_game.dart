import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mindplay/features/flexibility/flex_controller.dart';
import 'package:mindplay/features/flexibility/flex_models.dart';
import 'package:mindplay/features/flexibility/flex_services.dart';
import 'package:mindplay/features/flexibility/flex_widgets.dart';
import '../../widgets/nafas_widgets.dart';

/// Mini-game 1: Flexibility & Movement ("Pose & Flow").
/// Input: [task] (coach task, optional). Output: controller.completeSession(SessionResult).
class PoseFlowGame extends StatefulWidget {
  final FlexibilityController controller;
  final FlexTask? task;
  final String poseName;
  final PoseDetectionService? poseService;
  final VoidCallback onExit, onSwitch;
  const PoseFlowGame(
      {super.key,
      required this.controller,
      required this.onExit,
      required this.onSwitch,
      this.task,
      this.poseService,
      this.poseName = 'Sun Salutation Flow'});
  @override
  State<PoseFlowGame> createState() => _PoseFlowGameState();
}

class _PoseFlowGameState extends State<PoseFlowGame>
    with TickerProviderStateMixin {
  // Inhale 3s -> Hold 2s -> Exhale 4s
  late final AnimationController _cycle =
      AnimationController(vsync: this, duration: const Duration(seconds: 9))
        ..repeat();
  late final AnimationController _loop = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500))
    ..repeat(reverse: true);
  late final PoseDetectionService _pose =
      widget.poseService ?? SimulatedPoseService();
  late final bool _ownsPose = widget.poseService == null;

  int _reps = 0, _score = 0;
  bool _paused = false, _done = false, _cameraOn = true, _perfect = false;
  String? _feedback;

  int get _target => math.max(1, widget.task?.targetUnits ?? 8);
  int get _xp => widget.task?.xpReward ?? 50;

  @override
  void initState() {
    super.initState();
    _pose.start();
  }

  @override
  void dispose() {
    _cycle.dispose();
    _loop.dispose();
    if (_ownsPose) _pose.dispose();
    super.dispose();
  }

  (String, int) _phase() {
    final t = _cycle.value * 9;
    if (t < 3) return ('Inhale', (3 - t).ceil());
    if (t < 5) return ('Hold', (5 - t).ceil());
    return ('Exhale', (9 - t).ceil());
  }

  void _countRep() {
    if (_paused || _done) return;
    widget.controller.tick();
    final t = _cycle.value * 9;
    final inSync = t >= 7 || t < 1;
    setState(() {
      _reps++;
      _score += inSync ? 15 : 10;
      _perfect = inSync;
      _feedback =
          inSync ? 'Smooth Motion • Perfect Form!' : 'Nice! Match the rhythm';
    });
    if (_reps >= _target) _finish();
  }

  void _finish() {
    _cycle.stop();
    _loop.stop();
    _score += 50;
    widget.controller.completeSession(SessionResult(
        gameType: FlexGame.pose,
        completedUnits: _reps,
        scoreEarned: _score,
        xpEarned: _xp,
        taskId: widget.task?.id));
    setState(() => _done = true);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _cycle.stop();
      _loop.stop();
    } else {
      _cycle.repeat();
      _loop.repeat(reverse: true);
    }
  }

  void _toggleCamera() {
    setState(() => _cameraOn = !_cameraOn);
    _pose.setEnabled(_cameraOn);
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return SessionSummary(
        title: 'Flow Complete!',
        subtitle: 'You finished $_reps reps of ${widget.poseName}',
        stats: [('Reps', '$_reps'), ('Score', '+$_score'), ('XP', '+$_xp')],
        onHub: widget.onExit,
        otherLabel: 'Try Conscious Breath',
        onOther: widget.onSwitch,
      );
    }
    return Column(children: [
      FlexHeader(
          title: 'F - Flexibility Mini-Game',
          subtitle: 'Pose: ${widget.poseName}',
          onBack: widget.onExit,
          controller: widget.controller),
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (widget.task != null)
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FlexChip('Coach Task: ${widget.task!.title}',
                            icon: Icons.assignment_turned_in_outlined))),
              _guideCard(),
              const SizedBox(height: 14),
              _trackerCard(),
              const SizedBox(height: 14),
              _rewardCard(),
              const SizedBox(height: 14),
              AmberButton(
                  label: 'Tap if Rep Done • Count Rep',
                  icon: Icons.check_circle_outline,
                  onTap: _paused ? null : _countRep),
              const SizedBox(height: 10),
              SplitButton(
                  left: _paused ? 'Resume Session' : 'Pause Session',
                  onLeft: _togglePause,
                  right: 'Skip to Next',
                  onRight: widget.onSwitch),
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: widget.controller,
                builder: (_, __) => GestureDetector(
                  onTap: widget.controller.toggleSound,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                            widget.controller.soundOn
                                ? Icons.graphic_eq
                                : Icons.volume_off_rounded,
                            size: 16,
                            color: Colors.white38),
                        const SizedBox(width: 6),
                        Text(
                            widget.controller.soundOn
                                ? 'Sound On • ASMR Coach Audio Playing'
                                : 'Sound Off • Tap to enable coach audio',
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12.5)),
                      ]),
                ),
              ),
            ]),
      ),
    ]);
  }

  Widget _guideCard() => FlexCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          SizedBox(
            height: 190,
            child: Stack(children: [
              Positioned.fill(
                  child: AnimatedBuilder(
                      animation: _loop,
                      builder: (_, __) => CustomPaint(
                          painter: _FigurePainter(
                              Curves.easeInOut.transform(_loop.value))))),
              const Positioned(
                  left: 12,
                  top: 12,
                  child: FlexChip('3s Loop • Watch Form',
                      icon: Icons.videocam_outlined, color: Colors.white70)),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(children: [
              Icon(Icons.shield_outlined, size: 15, color: kGlow),
              SizedBox(width: 8),
              Expanded(
                  child: Text(
                      'Keep knees soft • Move slowly • Stop if you feel sharp pain',
                      style: TextStyle(color: Colors.white60, fontSize: 12))),
            ]),
          ),
        ]),
      );

  Widget _trackerCard() => FlexCard(
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pose & Rep Tracker', style: kHeading),
                    const Text('Subtle live front-facing preview', style: kSub),
                    const SizedBox(height: 12),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(children: [
                          _ring(),
                          const SizedBox(width: 10),
                          _breathBadge()
                        ])),
                  ]),
            ),
            const SizedBox(width: 10),
            _camera(),
          ]),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Colors.white12, height: 1)),
          _rhythm(),
        ]),
      );

  Widget _ring() => SizedBox(
        width: 92,
        height: 92,
        child: Stack(alignment: Alignment.center, children: [
          Positioned.fill(
              child: CustomPaint(painter: _RingPainter(_reps / _target))),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text.rich(TextSpan(children: [
              TextSpan(
                  text: '$_reps',
                  style: const TextStyle(
                      color: kAmber,
                      fontSize: 30,
                      fontWeight: FontWeight.w800)),
              TextSpan(
                  text: ' / $_target',
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ])),
            const Text('Reps', style: kSub),
          ]),
        ]),
      );

  Widget _breathBadge() => AnimatedBuilder(
        animation: _cycle,
        builder: (_, __) {
          final (name, secs) = _phase();
          return Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                  colors: [kGlow.withOpacity(.18), Colors.transparent]),
              border: Border.all(color: kGlow.withOpacity(.6), width: 1.5),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(name,
                  style: const TextStyle(
                      color: kGlow, fontWeight: FontWeight.w700, fontSize: 14)),
              Text('${secs}s',
                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          );
        },
      );

  Widget _camera() => SizedBox(
        width: 128,
        height: 156,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: const Color(0xFF16202B),
            child: ValueListenableBuilder<PoseStatus>(
              valueListenable: _pose.status,
              builder: (_, st, __) {
                switch (st) {
                  case PoseStatus.detected:
                    return Stack(fit: StackFit.expand, children: [
                      CustomPaint(painter: _SkeletonPainter()),
                      Positioned(
                        top: 6,
                        left: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8)),
                          child: const Row(children: [
                            Icon(Icons.circle,
                                size: 7, color: Color(0xFF5EE0B0)),
                            SizedBox(width: 4),
                            Expanded(
                                child: Text(
                                    'Full Body Detected • Framing Perfect',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 8.5))),
                          ]),
                        ),
                      ),
                      Positioned(
                          bottom: 4,
                          right: 4,
                          child: InkWell(
                              onTap: _toggleCamera,
                              child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(Icons.videocam_off_outlined,
                                      size: 18, color: Colors.white60)))),
                    ]);
                  case PoseStatus.searching:
                    return const Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: kGlow)),
                        SizedBox(height: 8),
                        Text('Framing…',
                            style:
                                TextStyle(color: Colors.white60, fontSize: 11)),
                      ]),
                    );
                  case PoseStatus.off:
                    return InkWell(
                      onTap: _toggleCamera,
                      child: const Center(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.videocam_off_outlined,
                              color: Colors.white54),
                          SizedBox(height: 6),
                          Text('Camera off',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          Text('Tap / Rhythm Mode',
                              style: TextStyle(
                                  color: kAmber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Tap to retry camera',
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 9.5)),
                        ]),
                      ),
                    );
                }
              },
            ),
          ),
        ),
      );

  Widget _rhythm() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Text('Rhythm Flow Bar', style: kHeading),
          const Spacer(),
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _feedback == null
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : Text(
                      _feedback!,
                      key: ValueKey(_feedback),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _perfect ? const Color(0xFF5EE0B0) : kAmber,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: _cycle,
          builder: (_, __) {
            final t = _cycle.value * 9;
            final inSync = t >= 7 || t < 1;
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Container(
                    height: 12,
                    color: Colors.white.withOpacity(.08),
                  ),
                  FractionallySizedBox(
                    widthFactor: _cycle.value.clamp(0.0, 1.0),
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: inSync
                              ? [const Color(0xFF5EE0B0), kGlow]
                              : [kAmberDeep, kAmber],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Inhale (3s)', style: kSub),
            Text('Hold (2s)', style: kSub),
            Text('Exhale • Rep Window (4s)', style: kSub),
          ],
        ),
      ]);

  Widget _rewardCard() => FlexCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, color: kAmber, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Session Reward', style: kHeading),
                  Text(
                    '+$_xp XP on completion (+50 rep bonus)',
                    style: kSub,
                  ),
                ],
              ),
            ),
            Text(
              '+$_score pts',
              style: const TextStyle(
                color: kAmber,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 10) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = Colors.white.withOpacity(.10),
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..color = kAmber,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

class _FigurePainter extends CustomPainter {
  final double t;
  const _FigurePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kAmber.withOpacity(.85)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width * 0.5;
    final topY = size.height * 0.24 + (1 - t) * 14;
    final hipY = size.height * 0.58;
    final footY = size.height * 0.86;

    // Head
    canvas.drawCircle(Offset(cx, topY), 11, paint);
    // Torso
    canvas.drawLine(Offset(cx, topY + 11), Offset(cx, hipY), paint);
    // Arms rising with flow
    final armY = topY + 18 - t * 22;
    canvas.drawLine(Offset(cx, topY + 18), Offset(cx - 28, armY), paint);
    canvas.drawLine(Offset(cx, topY + 18), Offset(cx + 28, armY), paint);
    // Legs
    canvas.drawLine(Offset(cx, hipY), Offset(cx - 18, footY), paint);
    canvas.drawLine(Offset(cx, hipY), Offset(cx + 18, footY), paint);
  }

  @override
  bool shouldRepaint(covariant _FigurePainter old) => old.t != t;
}

class _SkeletonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = kGlow.withOpacity(.75)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final jointPaint = Paint()..color = const Color(0xFF5EE0B0);

    final cx = size.width * 0.5;
    final points = <Offset>[
      Offset(cx, size.height * 0.28), // head/neck
      Offset(cx - 20, size.height * 0.42), // L shoulder
      Offset(cx + 20, size.height * 0.42), // R shoulder
      Offset(cx, size.height * 0.58), // hips
      Offset(cx - 16, size.height * 0.82), // L ankle
      Offset(cx + 16, size.height * 0.82), // R ankle
    ];

    canvas.drawLine(points[1], points[2], linePaint);
    canvas.drawLine(points[0], points[3], linePaint);
    canvas.drawLine(points[3], points[4], linePaint);
    canvas.drawLine(points[3], points[5], linePaint);

    for (final p in points) {
      canvas.drawCircle(p, 3.5, jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:mindplay/features/flexibility/flex_controller.dart';
// import 'package:mindplay/features/flexibility/flex_models.dart';
// import 'package:mindplay/features/flexibility/flex_services.dart';
// import 'package:mindplay/features/flexibility/flex_widgets.dart';
// import '../../widgets/nafas_widgets.dart';

// /// Mini-game 1: Flexibility & Movement ("Pose & Flow").
// /// Input: [task] (coach task, optional). Output: controller.completeSession(SessionResult).
// class PoseFlowGame extends StatefulWidget {
//   final FlexibilityController controller;
//   final FlexTask? task;
//   final String poseName;
//   final PoseDetectionService? poseService; // inject a real camera service later
//   final VoidCallback onExit, onSwitch;
//   const PoseFlowGame(
//       {super.key,
//       required this.controller,
//       required this.onExit,
//       required this.onSwitch,
//       this.task,
//       this.poseService,
//       this.poseName = 'Sun Salutation Flow'});
//   @override
//   State<PoseFlowGame> createState() => _PoseFlowGameState();
// }

// class _PoseFlowGameState extends State<PoseFlowGame>
//     with TickerProviderStateMixin {
//   // Inhale 3s -> Hold 2s -> Exhale 4s
//   late final AnimationController _cycle =
//       AnimationController(vsync: this, duration: const Duration(seconds: 9))
//         ..repeat();
//   late final AnimationController _loop = AnimationController(
//       vsync: this, duration: const Duration(milliseconds: 1500))
//     ..repeat(reverse: true);
//   late final PoseDetectionService _pose =
//       widget.poseService ?? SimulatedPoseService();
//   late final bool _ownsPose = widget.poseService == null;

//   int _reps = 0, _score = 0;
//   bool _paused = false, _done = false, _cameraOn = true, _perfect = false;
//   String? _feedback;

//   int get _target => widget.task?.targetUnits ?? 8;
//   int get _xp => widget.task?.xpReward ?? 50;

//   @override
//   void initState() {
//     super.initState();
//     _pose.start();
//   }

//   @override
//   void dispose() {
//     _cycle.dispose();
//     _loop.dispose();
//     if (_ownsPose) _pose.dispose();
//     super.dispose();
//   }

//   (String, int) _phase() {
//     final t = _cycle.value * 9;
//     if (t < 3) return ('Inhale', (3 - t).ceil());
//     if (t < 5) return ('Hold', (5 - t).ceil());
//     return ('Exhale', (9 - t).ceil());
//   }

//   void _countRep() {
//     if (_paused || _done) return;
//     widget.controller.tick();
//     final t = _cycle.value * 9;
//     final inSync = t >= 7 || t < 1; // end of exhale / start of inhale
//     setState(() {
//       _reps++;
//       _score += inSync ? 15 : 10;
//       _perfect = inSync;
//       _feedback =
//           inSync ? 'Smooth Motion • Perfect Form!' : 'Nice! Match the rhythm';
//     });
//     if (_reps >= _target) _finish();
//   }

//   void _finish() {
//     _cycle.stop();
//     _loop.stop();
//     _score += 50; // completion bonus
//     widget.controller.completeSession(SessionResult(
//         gameType: FlexGame.pose,
//         completedUnits: _reps,
//         scoreEarned: _score,
//         xpEarned: _xp,
//         taskId: widget.task?.id));
//     setState(() => _done = true);
//   }

//   void _togglePause() {
//     setState(() => _paused = !_paused);
//     _paused ? _cycle.stop() : _cycle.repeat();
//   }

//   void _toggleCamera() {
//     setState(() => _cameraOn = !_cameraOn);
//     _pose.setEnabled(_cameraOn);
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_done) {
//       return SessionSummary(
//         title: 'Flow Complete!',
//         subtitle: 'You finished $_reps reps of ${widget.poseName}',
//         stats: [('Reps', '$_reps'), ('Score', '+$_score'), ('XP', '+$_xp')],
//         onHub: widget.onExit,
//         otherLabel: 'Try Conscious Breath',
//         onOther: widget.onSwitch,
//       );
//     }
//     return Column(children: [
//       FlexHeader(
//           title: 'F - Flexibility Mini-Game',
//           subtitle: 'Pose: ${widget.poseName}',
//           onBack: widget.onExit,
//           controller: widget.controller),
//       Expanded(
//         child: ListView(
//             padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
//             children: [
//               if (widget.task != null)
//                 Align(
//                     alignment: Alignment.centerLeft,
//                     child: Padding(
//                         padding: const EdgeInsets.only(bottom: 10),
//                         child: FlexChip('Coach Task: ${widget.task!.title}',
//                             icon: Icons.assignment_turned_in_outlined))),
//               _guideCard(),
//               const SizedBox(height: 14),
//               _trackerCard(),
//               const SizedBox(height: 14),
//               _rewardCard(),
//               const SizedBox(height: 14),
//               AmberButton(
//                   label: 'Tap if Rep Done • Count Rep',
//                   icon: Icons.check_circle_outline,
//                   onTap: _paused ? null : _countRep),
//               const SizedBox(height: 10),
//               SplitButton(
//                   left: _paused ? 'Resume Session' : 'Pause Session',
//                   onLeft: _togglePause,
//                   right: 'Skip to Next',
//                   onRight: widget.onSwitch),
//               const SizedBox(height: 14),
//               ListenableBuilder(
//                 listenable: widget.controller,
//                 builder: (_, __) => GestureDetector(
//                   onTap: widget.controller.toggleSound,
//                   child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                             widget.controller.soundOn
//                                 ? Icons.graphic_eq
//                                 : Icons.volume_off_rounded,
//                             size: 16,
//                             color: Colors.white38),
//                         const SizedBox(width: 6),
//                         Text(
//                             widget.controller.soundOn
//                                 ? 'Sound On • ASMR Coach Audio Playing'
//                                 : 'Sound Off • Tap to enable coach audio',
//                             style: const TextStyle(
//                                 color: Colors.white38, fontSize: 12.5)),
//                       ]),
//                 ),
//               ),
//             ]),
//       ),
//     ]);
//   }

//   Widget _guideCard() => FlexCard(
//         padding: EdgeInsets.zero,
//         child: Column(children: [
//           SizedBox(
//             height: 190,
//             child: Stack(children: [
//               Positioned.fill(
//                   child: AnimatedBuilder(
//                       animation: _loop,
//                       builder: (_, __) => CustomPaint(
//                           painter: _FigurePainter(
//                               Curves.easeInOut.transform(_loop.value))))),
//               const Positioned(
//                   left: 12,
//                   top: 12,
//                   child: FlexChip('3s Loop • Watch Form',
//                       icon: Icons.videocam_outlined, color: Colors.white70)),
//             ]),
//           ),
//           const Padding(
//             padding: EdgeInsets.fromLTRB(14, 0, 14, 12),
//             child: Row(children: [
//               Icon(Icons.shield_outlined, size: 15, color: kGlow),
//               SizedBox(width: 8),
//               Expanded(
//                   child: Text(
//                       'Keep knees soft • Move slowly • Stop if you feel sharp pain',
//                       style: TextStyle(color: Colors.white60, fontSize: 12))),
//             ]),
//           ),
//         ]),
//       );

//   Widget _trackerCard() => FlexCard(
//         child: Column(children: [
//           Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Expanded(
//               child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Pose & Rep Tracker', style: kHeading),
//                     const Text('Subtle live front-facing preview', style: kSub),
//                     const SizedBox(height: 12),
//                     FittedBox(
//                         fit: BoxFit.scaleDown,
//                         alignment: Alignment.centerLeft,
//                         child: Row(children: [
//                           _ring(),
//                           const SizedBox(width: 10),
//                           _breathBadge()
//                         ])),
//                   ]),
//             ),
//             const SizedBox(width: 10),
//             _camera(),
//           ]),
//           const Padding(
//               padding: EdgeInsets.symmetric(vertical: 12),
//               child: Divider(color: Colors.white12, height: 1)),
//           _rhythm(),
//         ]),
//       );

//   Widget _ring() => SizedBox(
//         width: 92,
//         height: 92,
//         child: Stack(alignment: Alignment.center, children: [
//           Positioned.fill(
//               child: CustomPaint(painter: _RingPainter(_reps / _target))),
//           Column(mainAxisSize: MainAxisSize.min, children: [
//             Text.rich(TextSpan(children: [
//               TextSpan(
//                   text: '$_reps',
//                   style: const TextStyle(
//                       color: kAmber,
//                       fontSize: 30,
//                       fontWeight: FontWeight.w800)),
//               TextSpan(
//                   text: ' / $_target',
//                   style: const TextStyle(color: Colors.white70, fontSize: 14)),
//             ])),
//             const Text('Reps', style: kSub),
//           ]),
//         ]),
//       );

//   Widget _breathBadge() => AnimatedBuilder(
//         animation: _cycle,
//         builder: (_, __) {
//           final (name, secs) = _phase();
//           return Container(
//             width: 72,
//             height: 72,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                   colors: [kGlow.withOpacity(.18), Colors.transparent]),
//               border: Border.all(color: kGlow.withOpacity(.6), width: 1.5),
//             ),
//             child:
//                 Column(mainAxisAlignment: MainAxisAlignment.center, children: [
//               Text(name,
//                   style: const TextStyle(
//                       color: kGlow, fontWeight: FontWeight.w700, fontSize: 14)),
//               Text('${secs}s',
//                   style: const TextStyle(color: Colors.white54, fontSize: 11)),
//             ]),
//           );
//         },
//       );

//   Widget _camera() => SizedBox(
//         width: 128,
//         height: 156,
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: Container(
//             color: const Color(0xFF16202B),
//             child: ValueListenableBuilder<PoseStatus>(
//               valueListenable: _pose.status,
//               builder: (_, st, __) {
//                 switch (st) {
//                   case PoseStatus.detected:
//                     return Stack(fit: StackFit.expand, children: [
//                       CustomPaint(painter: _SkeletonPainter()),
//                       Positioned(
//                         top: 6,
//                         left: 6,
//                         right: 6,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 6, vertical: 4),
//                           decoration: BoxDecoration(
//                               color: Colors.black54,
//                               borderRadius: BorderRadius.circular(8)),
//                           child: const Row(children: [
//                             Icon(Icons.circle,
//                                 size: 7, color: Color(0xFF5EE0B0)),
//                             SizedBox(width: 4),
//                             Expanded(
//                                 child: Text(
//                                     'Full Body Detected • Framing Perfect',
//                                     style: TextStyle(
//                                         color: Colors.white, fontSize: 8.5))),
//                           ]),
//                         ),
//                       ),
//                       Positioned(
//                           bottom: 4,
//                           right: 4,
//                           child: InkWell(
//                               onTap: _toggleCamera,
//                               child: const Padding(
//                                   padding: EdgeInsets.all(4),
//                                   child: Icon(Icons.videocam_off_outlined,
//                                       size: 18, color: Colors.white60)))),
//                     ]);
//                   case PoseStatus.searching:
//                     return const Center(
//                       child: Column(mainAxisSize: MainAxisSize.min, children: [
//                         SizedBox(
//                             width: 22,
//                             height: 22,
//                             child: CircularProgressIndicator(
//                                 strokeWidth: 2, color: kGlow)),
//                         SizedBox(height: 8),
//                         Text('Framing…',
//                             style:
//                                 TextStyle(color: Colors.white60, fontSize: 11)),
//                       ]),
//                     );
//                   case PoseStatus.off:
//                     return InkWell(
//                       onTap: _toggleCamera,
//                       child: const Center(
//                         child:
//                             Column(mainAxisSize: MainAxisSize.min, children: [
//                           Icon(Icons.videocam_off_outlined,
//                               color: Colors.white54),
//                           SizedBox(height: 6),
//                           Text('Camera off',
//                               style: TextStyle(
//                                   color: Colors.white70, fontSize: 12)),
//                           Text('Tap / Rhythm Mode',
//                               style: TextStyle(
//                                   color: kAmber,
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w700)),
//                           SizedBox(height: 4),
//                           Text('Tap to retry camera',
//                               style: TextStyle(
//                                   color: Colors.white38, fontSize: 9.5)),
//                         ]),
//                       ),
//                     );
//                 }
//               },
//             ),
//           ),
//         ),
//       );

//   Widget _rhythm() =>
//       Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
//         Row(children: [
//           const Text('Rhythm Flow Bar', style: kHeading),
//           const Spacer(),
//           Flexible(
//             child: AnimatedSwitcher(
//               duration: const Duration(milliseconds: 250),
//               child: _feedback == null
//                   ? const SizedBox.shrink(key: ValueKey('none'))
//                   : FlexChip(_feedback!,
//                       key: ValueKey(_feedback),
//                       icon: Icons.auto_awesome,
//                       color: _perfect ? const Color(0xFF5EE0B0) : kAmber),
//             ),
//           ),
//         ]),
//         const Text('Tap to Sync or Follow Rhythm', style: kSub),
//         const SizedBox(height: 12),
//         AnimatedBuilder(
//           animation: _cycle,
//           builder: (_, __) {
//             final t = _cycle.value * 9;
//             final a = t < 3 ? 0 : (t < 5 ? 1 : 2);
//             Color c(int i) => a == i ? kAmber : Colors.white54;
//             return Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   SizedBox(
//                       height: 28,
//                       child:
//                           CustomPaint(painter: _RhythmPainter(_cycle.value))),
//                   const SizedBox(height: 6),
//                   Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text('Inhale 3s',
//                             style: TextStyle(color: c(0), fontSize: 12.5)),
//                         const Icon(Icons.arrow_right_alt,
//                             size: 16, color: Colors.white38),
//                         Text('Hold 2s',
//                             style: TextStyle(color: c(1), fontSize: 12.5)),
//                         const Icon(Icons.arrow_right_alt,
//                             size: 16, color: Colors.white38),
//                         Text('Exhale 4s',
//                             style: TextStyle(color: c(2), fontSize: 12.5)),
//                       ]),
//                 ]);
//           },
//         ),
//       ]);

//   Widget _rewardCard() => FlexCard(
//         edge: kAmber,
//         child: Row(children: [
//           SizedBox(
//             width: 46,
//             height: 46,
//             child: Stack(alignment: Alignment.center, children: [
//               Positioned.fill(
//                   child: CustomPaint(
//                       painter: _RingPainter(_reps / _target, stroke: 4))),
//               const Icon(Icons.star_rounded, color: kAmber, size: 22),
//             ]),
//           ),
//           const SizedBox(width: 12),
//           const Expanded(
//             child:
//                 Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Text('Next Reward:',
//                   style: TextStyle(color: Colors.white70, fontSize: 13)),
//               Text('+50 Score • Keep Going!',
//                   style: TextStyle(
//                       color: kAmber,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w700)),
//             ]),
//           ),
//           const Column(mainAxisSize: MainAxisSize.min, children: [
//             Icon(Icons.workspace_premium_rounded, color: kAmber, size: 30),
//             Text('Flexibility Badge',
//                 style: TextStyle(color: Colors.white60, fontSize: 10)),
//           ]),
//         ]),
//       );
// }

// // ---------------- painters ----------------
// class _RingPainter extends CustomPainter {
//   final double p, stroke;
//   _RingPainter(this.p, {this.stroke = 9});
//   @override
//   void paint(Canvas canvas, Size s) {
//     final c = s.center(Offset.zero);
//     final r = s.width / 2 - stroke;
//     canvas.drawCircle(
//         c,
//         r,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = stroke
//           ..color = Colors.white.withOpacity(.10));
//     final rect = Rect.fromCircle(center: c, radius: r);
//     final sweep = 2 * math.pi * p.clamp(0.0, 1.0);
//     canvas.drawArc(
//         rect,
//         -math.pi / 2,
//         sweep,
//         false,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = stroke + 4
//           ..strokeCap = StrokeCap.round
//           ..color = kAmber.withOpacity(.35)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
//     canvas.drawArc(
//         rect,
//         -math.pi / 2,
//         sweep,
//         false,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = stroke
//           ..strokeCap = StrokeCap.round
//           ..color = kAmber);
//   }

//   @override
//   bool shouldRepaint(covariant _RingPainter o) => o.p != p;
// }

// class _RhythmPainter extends CustomPainter {
//   final double v;
//   _RhythmPainter(this.v);
//   @override
//   void paint(Canvas canvas, Size s) {
//     final w = s.width, h = s.height;
//     final rr = RRect.fromRectAndRadius(
//         Rect.fromLTWH(0, h / 2 - 7, w, 14), const Radius.circular(7));
//     canvas.drawRRect(rr, Paint()..color = Colors.white.withOpacity(.08));
//     canvas.drawRRect(
//         rr,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..color = Colors.white.withOpacity(.12));
//     canvas.save();
//     canvas.clipRRect(rr);
//     canvas.drawRect(
//         Rect.fromLTWH(0, h / 2 - 7, w * v, 14),
//         Paint()
//           ..shader = LinearGradient(colors: [kGlow.withOpacity(.9), kAmber])
//               .createShader(Rect.fromLTWH(0, 0, w, h)));
//     canvas.restore();
//     for (final f in [3 / 9, 5 / 9]) {
//       canvas.drawLine(Offset(w * f, h / 2 - 7), Offset(w * f, h / 2 + 7),
//           Paint()..color = Colors.white24);
//     }
//     final wave = Path();
//     for (var x = w * 3 / 9; x <= w * 5 / 9; x += 2) {
//       final y = h / 2 + math.sin(x / w * 40 + v * 24) * 5;
//       x == w * 3 / 9 ? wave.moveTo(x, y) : wave.lineTo(x, y);
//     }
//     canvas.drawPath(
//         wave,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 2
//           ..color = kAmber.withOpacity(.85));
//     final m = Offset(w * v, h / 2);
//     canvas.drawCircle(
//         m,
//         11,
//         Paint()
//           ..color = kAmber.withOpacity(.35)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
//     canvas.drawCircle(m, 7, Paint()..color = kAmber);
//   }

//   @override
//   bool shouldRepaint(covariant _RhythmPainter o) => o.v != v;
// }

// /// Looping exercise guide: skeleton morphs between standing and warrior-lunge (arms up).
// class _FigurePainter extends CustomPainter {
//   final double k;
//   _FigurePainter(this.k);
//   // 0 head,1 neck,2 hip,3 elbowR,4 handR,5 elbowL,6 handL,7 kneeR,8 footR,9 kneeL,10 footL
//   static const _a = [
//     Offset(.5, .20),
//     Offset(.5, .30),
//     Offset(.5, .55),
//     Offset(.58, .42),
//     Offset(.60, .55),
//     Offset(.42, .42),
//     Offset(.40, .55),
//     Offset(.54, .72),
//     Offset(.55, .88),
//     Offset(.46, .72),
//     Offset(.45, .88)
//   ];
//   static const _b = [
//     Offset(.50, .22),
//     Offset(.50, .31),
//     Offset(.50, .56),
//     Offset(.55, .19),
//     Offset(.57, .06),
//     Offset(.46, .20),
//     Offset(.45, .08),
//     Offset(.67, .71),
//     Offset(.74, .88),
//     Offset(.38, .72),
//     Offset(.27, .88)
//   ];

//   @override
//   void paint(Canvas canvas, Size size) {
//     final s = size.height, cx = size.width / 2;
//     Offset at(int i) {
//       final p = Offset.lerp(_a[i], _b[i], k)!;
//       return Offset(cx + (p.dx - .5) * s, p.dy * s);
//     }

//     final tri = Path()
//       ..moveTo(cx, s * .06)
//       ..lineTo(cx + s * .42, s * .9)
//       ..lineTo(cx - s * .42, s * .9)
//       ..close();
//     final sh =
//         LinearGradient(colors: [kGlow.withOpacity(.9), kAmber.withOpacity(.9)])
//             .createShader(tri.getBounds());
//     canvas.drawPath(
//         tri,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 7
//           ..shader = sh
//           ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
//     canvas.drawPath(
//         tri,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1.5
//           ..shader = sh);
//     canvas.drawOval(
//         Rect.fromCenter(
//             center: Offset(cx, s * .93), width: s * .9, height: s * .07),
//         Paint()..color = Colors.white.withOpacity(.10));

//     final line = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 5
//       ..strokeCap = StrokeCap.round
//       ..color = Colors.white.withOpacity(.92);
//     final glow = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 11
//       ..strokeCap = StrokeCap.round
//       ..color = kGlow.withOpacity(.3)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
//     for (final b in const [
//       [1, 2],
//       [1, 3],
//       [3, 4],
//       [1, 5],
//       [5, 6],
//       [2, 7],
//       [7, 8],
//       [2, 9],
//       [9, 10]
//     ]) {
//       canvas.drawLine(at(b[0]), at(b[1]), glow);
//       canvas.drawLine(at(b[0]), at(b[1]), line);
//     }
//     canvas.drawCircle(
//         at(0), s * .055, Paint()..color = Colors.white.withOpacity(.92));
//     for (var i = 3; i <= 10; i++) {
//       canvas.drawCircle(at(i), 3.5, Paint()..color = kGlow);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _FigurePainter o) => o.k != k;
// }

// class _SkeletonPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size s) {
//     final w = s.width, h = s.height;
//     Offset p(double x, double y) => Offset(w * x, h * y);
//     final line = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.2
//       ..strokeCap = StrokeCap.round
//       ..color = kGlow;
//     for (final b in [
//       [p(.5, .30), p(.5, .58)],
//       [p(.12, .40), p(.88, .40)],
//       [p(.5, .58), p(.30, .92)],
//       [p(.5, .58), p(.70, .92)],
//     ]) {
//       canvas.drawLine(b[0], b[1], line);
//     }
//     canvas.drawCircle(
//         p(.5, .24),
//         h * .06,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 2
//           ..color = kGlow);
//     final br = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2
//       ..color = Colors.white70;
//     const l = 14.0;
//     for (final c in [p(.08, .22), p(.92, .22), p(.08, .96), p(.92, .96)]) {
//       final dx = c.dx < w / 2 ? 1.0 : -1.0, dy = c.dy < h / 2 ? 1.0 : -1.0;
//       canvas.drawLine(c, c + Offset(dx * l, 0), br);
//       canvas.drawLine(c, c + Offset(0, dy * l), br);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter o) => false;
// }
