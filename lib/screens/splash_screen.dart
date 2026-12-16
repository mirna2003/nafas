// import 'package:flutter/material.dart';
// import 'login_screen.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _c = AnimationController(
//       vsync: this, duration: const Duration(milliseconds: 1400))
//     ..forward();

//   @override
//   void initState() {
//     super.initState();
//     Future.delayed(const Duration(milliseconds: 2600), () {
//       if (!mounted) return;
//       Navigator.pushReplacement(
//           context, MaterialPageRoute(builder: (_) => const LoginScreen()));
//     });
//   }

//   @override
//   void dispose() {
//     _c.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//         body: Container(
//           decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Color(0xFF7C5CFF), Color(0xFF58C7D8)])),
//           child: Center(
//             child: FadeTransition(
//               opacity: _c,
//               child: ScaleTransition(
//                 scale: Tween(begin: 0.7, end: 1.0).animate(
//                     CurvedAnimation(parent: _c, curve: Curves.elasticOut)),
//                 child: const Column(mainAxisSize: MainAxisSize.min, children: [
//                   Text('🎮', style: TextStyle(fontSize: 72)),
//                   SizedBox(height: 12),
//                   Text('MindPlay',
//                       style: TextStyle(
//                           fontSize: 38,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.white)),
//                   SizedBox(height: 6),
//                   Text('Therapy that feels like play.',
//                       style: TextStyle(fontSize: 16, color: Colors.white70)),
//                 ]),
//               ),
//             ),
//           ),
//         ),
//       );
// }
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/nafas_widgets.dart';
import 'login_screen.dart';

class _Shard {
  final double u, ang, dist, size, rot;
  _Shard(this.u, this.ang, this.dist, this.size, this.rot);
}

/// Timeline (t = 0..1 over 8.2s):
/// 0.00-0.20 glass triangles form (3D tilt) | 0.12-0.28 N / AS / F appear with captions
/// 0.40-0.76 triangle shatters, letters scatter then snap to NAFAS
/// 0.88-1.00 wordmark glides up, then LoginScreen takes over (card rises in)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 8200));
  final _rnd = math.Random(11);
  late final List<Offset> _scatter = List.generate(
      5, (_) => Offset(_rnd.nextDouble() * 2 - 1, _rnd.nextDouble() * 2 - 1));
  late final List<double> _rot =
      List.generate(5, (_) => (_rnd.nextDouble() * 2 - 1) * 2.4);
  late final List<_Shard> _shards = List.generate(
      70,
      (_) => _Shard(
          _rnd.nextDouble(),
          _rnd.nextDouble() * 6.283,
          60 + _rnd.nextDouble() * 220,
          4 + _rnd.nextDouble() * 9,
          _rnd.nextDouble() * 6.283));
  static const _chars = ['N', 'A', 'F', 'A', 'S'];

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_next);
  }

  void _next() {
    if (!mounted) return;
    Navigator.pushReplacement(
        context,
        PageRouteBuilder(
            pageBuilder: (_, __, ___) => const LoginScreen(fromSplash: true),
            transitionDuration: Duration.zero));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _caption(String s, Offset at, double o) => Positioned(
        left: at.dx - 70,
        top: at.dy - 9,
        width: 140,
        child: Opacity(
          opacity: o,
          child: Text(s,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width, h = size.height;
    final cx = w / 2, cy = h * .42;
    final R = math.min(w * .36, h * .22);
    final wordTop = h * .2;
    final top = Offset(cx, cy - R);
    final bl = Offset(cx - R * .866, cy + R * .5);
    final br = Offset(cx + R * .866, cy + R * .5);
    final starts = [
      Offset(top.dx, top.dy + 8), // N
      Offset(bl.dx - 8, bl.dy - 14), // A
      Offset(br.dx + 4, br.dy - 14), // F
      Offset(cx, cy + R * .05), // A (second)
      Offset(bl.dx + 30, bl.dy - 14), // S
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: NafasBackground(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final form = Curves.easeOutCubic.transform(seg(t, 0, .2));
            final settle = seg(t, .2, .4);
            final tilt = math.sin(t * 10) * (1 - settle);
            final m = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateX(.5 * (1 - form) + .28 * tilt)
              ..rotateY(.32 * math.sin(t * 7) * (1 - settle))
              ..rotateZ((1 - form) * -1.3)
              ..scale(.25 + .75 * form, .25 + .75 * form, 1.0);

            final mv = Curves.easeInOutCubic.transform(seg(t, .88, 1.0));
            final wordY = cy + (wordTop - cy) * mv;
            final p = seg(t, .42, .76);
            final capO = Curves.easeOut.transform(seg(t, .16, .28)) *
                (1 - seg(t, .40, .48));
            final flash = math.sin(seg(t, .74, .86) * math.pi);

            final children = <Widget>[
              Positioned.fill(
                child: Transform(
                  origin: Offset(cx, cy),
                  transform: m,
                  child: CustomPaint(
                      painter: _TriPainter(t, Offset(cx, cy), R, _shards)),
                ),
              ),
              _caption('Nutrition', Offset(cx, top.dy + 40), capO),
              _caption(
                  'Assisted support', Offset(bl.dx + 22, bl.dy + 16), capO),
              _caption('Flexibility', Offset(br.dx, br.dy + 16), capO),
              // light streak at the moment the letters snap together
              Positioned(
                left: w * .05,
                width: w * .9,
                top: wordY - 1,
                child: Opacity(
                  opacity: flash,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.transparent,
                          kGlow.withOpacity(.9),
                          Colors.transparent
                        ]),
                        boxShadow: [
                          BoxShadow(
                              color: kGlow.withOpacity(.6), blurRadius: 14)
                        ]),
                  ),
                ),
              ),
            ];

            for (var i = 0; i < 5; i++) {
              final scat = Offset(
                  cx + _scatter[i].dx * w * .36, cy + _scatter[i].dy * h * .2);
              final end = Offset(cx + (i - 2) * kSlot, wordY);
              final q1 = Curves.easeOutCubic.transform(seg(p, 0, .55));
              final q2 = Curves.easeOutBack.transform(seg(p, .55, 1));
              final q2c = seg(p, .55, 1);
              var pos = Offset.lerp(starts[i], scat, q1)!;
              pos += Offset(math.sin(q1 * math.pi) * 28 * (i.isEven ? 1 : -1),
                  math.cos(q1 * math.pi * 1.5) * 18);
              pos += Offset(
                      math.sin(t * 26 + i) * 3, math.cos(t * 22 + i * 2) * 3) *
                  math.sin(p * math.pi);
              pos = Offset.lerp(pos, end, q2)!;
              final rot = _rot[i] * q1 * (1 - seg(p, .55, .95));
              final intro = Curves.easeOut.transform(seg(t, .12, .26));
              final sc = (1 + .18 * math.sin(p * math.pi)) * (.6 + .4 * intro);
              final op = i == 3 ? seg(t, .40, .50) : intro;
              final glow = .55 * (1 - q2c) + .25 + .6 * flash;
              children.add(Positioned(
                left: pos.dx - kSlot / 2,
                top: pos.dy - 24,
                child: Transform.rotate(
                  angle: rot,
                  child: Transform.scale(
                    scale: sc,
                    child: Opacity(
                        opacity: op,
                        child:
                            NafasLetter(_chars[i], weightT: q2c, glow: glow)),
                  ),
                ),
              ));
            }
            return Stack(children: children);
          },
        ),
      ),
    );
  }
}

class _TriPainter extends CustomPainter {
  final double t, r;
  final Offset c;
  final List<_Shard> shards;
  _TriPainter(this.t, this.c, this.r, this.shards);

  Path _tri(double rad) => Path()
    ..moveTo(c.dx, c.dy - rad)
    ..lineTo(c.dx + rad * .866, c.dy + rad * .5)
    ..lineTo(c.dx - rad * .866, c.dy + rad * .5)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final form = seg(t, 0, .2);
    final fade = 1 - seg(t, .38, .5);
    if (fade > 0) {
      final radii = [r, r * .72, r * .46];
      for (var k = 0; k < 3; k++) {
        final f =
            Curves.easeOut.transform((form * 1.5 - k * .25).clamp(0.0, 1.0));
        if (f <= 0) continue;
        final path = _tri(radii[k]);
        final shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kGlow.withOpacity(.95 * fade),
            kViolet.withOpacity(.95 * fade)
          ],
        ).createShader(path.getBounds());
        if (k == 0) {
          final band =
              Path.combine(PathOperation.difference, path, _tri(r * .84));
          canvas.drawPath(
              band,
              Paint()
                ..shader = LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      kGlow.withOpacity(.22 * fade * f),
                      kViolet.withOpacity(.10 * fade * f)
                    ]).createShader(path.getBounds()));
        }
        final metric = path.computeMetrics().first;
        final part = metric.extractPath(0, metric.length * f);
        canvas.drawPath(
            part,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7
              ..shader = shader
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
        canvas.drawPath(
            part,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7
              ..shader = shader);
        if (k == 0 && form >= 1) {
          final s = (t * 2.2) % 1.0;
          final e = math.min(metric.length, metric.length * (s + .1));
          canvas.drawPath(
              metric.extractPath(metric.length * s, e),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = Colors.white.withOpacity(.8 * fade)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
        }
      }
    }

    final sp = seg(t, .38, .76);
    if (sp > 0) {
      final metric = _tri(r).computeMetrics().first;
      final k = r / 150;
      for (final sh in shards) {
        final p0 = metric.getTangentForOffset(sh.u * metric.length)!.position;
        final pos = p0 +
            Offset(math.cos(sh.ang), math.sin(sh.ang)) *
                sh.dist *
                k *
                Curves.easeOut.transform(sp);
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(sh.rot + sp * 3);
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset.zero, width: sh.size, height: sh.size * .5),
            Paint()
              ..color = kGlow.withOpacity(((1 - sp) * .9).clamp(0.0, 1.0)));
        canvas.restore();
      }
      final sw = seg(t, .4, .76);
      final bell = math.sin(sw * math.pi);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(t * 12);
      for (var j = 0; j < 2; j++) {
        canvas.rotate(math.pi);
        final rect = Rect.fromCenter(
            center: Offset.zero,
            width: size.width * .9,
            height: size.width * .38);
        canvas.drawArc(
            rect,
            0,
            2.4,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7
              ..color = kGlow.withOpacity(.5 * bell)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
        canvas.drawArc(
            rect,
            0,
            2.4,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2
              ..color = Colors.white.withOpacity(.9 * bell));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _TriPainter old) => true;
}
