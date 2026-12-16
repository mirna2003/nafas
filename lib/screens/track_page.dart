import 'dart:math' as math;
import 'package:flutter/material.dart';

const kTrackPurple = Color(0xFF8B6CFF);
const kTrackBg1 = Color(0xFF0D0A24);
const kTrackBg2 = Color(0xFF1A1442);
const kTrackMuted = Color(0xFF8D86B8);

class TrackTask {
  final String title;
  final bool done;
  final VoidCallback? onStart;
  const TrackTask(this.title, {this.done = false, this.onStart});
}

/// Glass tile used by every card on the track pages.
class TrackGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const TrackGlass({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x553F3380), Color(0x331E1844)]),
            border: Border.all(color: Colors.white.withOpacity(.12)),
          ),
          child: child,
        ),
      );
}

/// Reusable "Track" screen (F Track / N Track) matching the design.
class TrackPage extends StatefulWidget {
  final String name, title, tagline, cardTitle, cardSub, progressTitle, progressUnit, tipTag, tipText, tipEmoji;
  final Widget hero;
  final IconData cardIcon;
  final List<Color> cardIconColors, tipColors;
  final Color accent;
  final int progressValue, progressMax, page, pageCount;
  final VoidCallback onCard, onTip, onBack;
  final VoidCallback? onProgressTap;
  final List<TrackTask> tasks;
  const TrackPage({
    super.key,
    required this.name,
    required this.title,
    required this.tagline,
    required this.hero,
    required this.cardIcon,
    required this.cardIconColors,
    required this.cardTitle,
    required this.cardSub,
    required this.onCard,
    required this.progressTitle,
    required this.progressValue,
    required this.progressMax,
    required this.progressUnit,
    required this.accent,
    required this.tipTag,
    required this.tipText,
    required this.tipEmoji,
    required this.tipColors,
    required this.onTip,
    required this.tasks,
    required this.onBack,
    this.onProgressTap,
    this.page = 0,
    this.pageCount = 1,
  });
  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final p = (w.progressValue / w.progressMax).clamp(0.0, 1.0);
    final shown = _all ? w.tasks : w.tasks.take(1).toList();
    return ListView(padding: EdgeInsets.zero, children: [
      SizedBox(
        height: 300,
        child: Stack(children: [
          Positioned.fill(child: w.hero),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.transparent, kTrackBg1.withOpacity(.95)], stops: const [0, .6, 1])),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(children: [
                  IconButton(onPressed: w.onBack, icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
                  Expanded(
                    child: Column(children: [
                      Text(w.name, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600)),
                      if (w.pageCount > 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            for (var i = 0; i < w.pageCount; i++)
                              Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(shape: BoxShape.circle, color: i == w.page ? Colors.white : Colors.white30)),
                          ]),
                        ),
                    ]),
                  ),
                  const SizedBox(width: 48),
                ]),
              ),
            ),
          ),
        ]),
      ),
      Text(w.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(w.tagline, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: [
          // entry card (Mini-Games / Balanced Plate Builder)
          TrackGlass(
            onTap: w.onCard,
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: Colors.white.withOpacity(.06)),
                child: ShaderMask(
                    shaderCallback: (r) => LinearGradient(colors: w.cardIconColors).createShader(r),
                    child: Icon(w.cardIcon, size: 34, color: Colors.white)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(w.cardTitle, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                  Text(w.cardSub, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ]),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white70),
            ]),
          ),
          const SizedBox(height: 12),
          // progress card
          TrackGlass(
            onTap: w.onProgressTap,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(w.progressTitle, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '${w.progressValue}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' / ${w.progressMax} ${w.progressUnit}', style: const TextStyle(color: Colors.white70, fontSize: 17)),
                  ])),
                  const SizedBox(height: 10),
                  FractionallySizedBox(
                    widthFactor: .72,
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: p, minHeight: 9, color: w.accent, backgroundColor: Colors.white12)),
                  ),
                ]),
              ),
              SizedBox(
                width: 58,
                height: 58,
                child: Stack(alignment: Alignment.center, children: [
                  Positioned.fill(child: CustomPaint(painter: _PctRing(p, w.accent))),
                  Text('${(p * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          // AI suggestion / smart swap
          TrackGlass(
            onTap: w.onTip,
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: w.tipColors)),
                child: Text(w.tipEmoji, style: const TextStyle(fontSize: 34)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF6C560)),
                    const SizedBox(width: 4),
                    Text(w.tipTag, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                  ]),
                  const SizedBox(height: 3),
                  Text(w.tipText, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white70),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Text("Today's Tasks", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (w.tasks.length > 1)
              GestureDetector(
                onTap: () => setState(() => _all = !_all),
                child: Text(_all ? 'Show less' : 'See all  ›', style: const TextStyle(color: kTrackPurple, fontSize: 14)),
              ),
          ]),
          const SizedBox(height: 10),
          if (shown.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('All done for today ✨', style: TextStyle(color: Colors.white70))),
          for (final t in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TrackGlass(
                padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                child: Row(children: [
                  Icon(t.done ? Icons.check_circle_rounded : Icons.circle_outlined, color: t.done ? kTrackPurple : Colors.white54, size: 26),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.title, style: TextStyle(color: Colors.white, fontSize: 15, decoration: t.done ? TextDecoration.lineThrough : null))),
                  if (!t.done && t.onStart != null)
                    GestureDetector(
                      onTap: t.onStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [Color(0xFF7C5CFF), Color(0xFF9B7BFF)])),
                        child: const Text('Start', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ]),
              ),
            ),
          const SizedBox(height: 16),
        ]),
      ),
    ]);
  }
}

class _PctRing extends CustomPainter {
  final double p;
  final Color color;
  _PctRing(this.p, this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2 - 4;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = Colors.white.withOpacity(.12));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * p, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round..color = color);
  }

  @override
  bool shouldRepaint(covariant _PctRing o) => o.p != p;
}

// ======================= HERO ILLUSTRATIONS =======================
class MeditationHero extends StatelessWidget {
  const MeditationHero({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _MeditationPainter());
}

class _MeditationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cx = w / 2;
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0D0A24), Color(0xFF3A2A7A), Color(0xFF8A5FD0), Color(0xFF1A1442)], stops: [0, .45, .78, 1]).createShader(rect));
    canvas.drawCircle(Offset(cx, h * .58), w * .5, Paint()..shader = RadialGradient(colors: [Colors.white.withOpacity(.28), Colors.transparent]).createShader(Rect.fromCircle(center: Offset(cx, h * .58), radius: w * .5)));
    Path tri(Offset c, double r) => Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * .866, c.dy + r * .5)
      ..lineTo(c.dx - r * .866, c.dy + r * .5)
      ..close();
    canvas.drawPath(tri(Offset(w * .1, h * .3), 24), Paint()..style = PaintingStyle.stroke..color = Colors.white.withOpacity(.18));
    canvas.drawPath(tri(Offset(w * .9, h * .32), 32), Paint()..style = PaintingStyle.stroke..color = Colors.white.withOpacity(.18));
    final big = Path()
      ..moveTo(cx, h * .1)
      ..lineTo(cx + h * .5, h * .8)
      ..lineTo(cx - h * .5, h * .8)
      ..close();
    canvas.drawPath(big, Paint()..style = PaintingStyle.stroke..strokeWidth = 8..color = const Color(0xFFC9B8FF).withOpacity(.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawPath(big, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFD9CCFF));
    // mountains
    final m = Path()
      ..moveTo(0, h * .82)
      ..lineTo(w * .12, h * .72)
      ..lineTo(w * .26, h * .80)
      ..lineTo(w * .40, h * .70)
      ..lineTo(w * .55, h * .82)
      ..lineTo(w * .72, h * .71)
      ..lineTo(w * .88, h * .80)
      ..lineTo(w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(m, Paint()..color = const Color(0xFF1A1236));
    // figure
    final s = h;
    final fig = Paint()..color = const Color(0xFF0A0620);
    final arm = Paint()..style = PaintingStyle.stroke..strokeWidth = s * .028..strokeCap = StrokeCap.round..color = const Color(0xFF0A0620);
    for (final d in [-1.0, 1.0]) {
      canvas.drawPath(Path()..moveTo(cx + d * s * .05, s * .52)..quadraticBezierTo(cx + d * s * .14, s * .40, cx + d * s * .012, s * .27), arm..style = PaintingStyle.stroke);
    }
    canvas.drawCircle(Offset(cx, s * .44), s * .04, fig);
    canvas.drawPath(Path()..moveTo(cx - s * .075, s * .50)..lineTo(cx + s * .075, s * .50)..lineTo(cx + s * .05, s * .66)..lineTo(cx - s * .05, s * .66)..close(), fig);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, s * .70), width: s * .38, height: s * .09), fig);
    for (final d in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(cx + d * s * .17, s * .705), s * .032, fig);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class BowlHero extends StatelessWidget {
  const BowlHero({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BowlPainter());
}

class _BowlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cx = w / 2, cy = h * .46;
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0D0A24), Color(0xFF2A2060), Color(0xFF1A1442)]).createShader(rect));
    final bw = math.min(w * .78, h * 1.15), bh = bw * .52;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, h * .84), width: bw * 1.1, height: 26), Paint()..color = Colors.black.withOpacity(.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    final body = Path()
      ..moveTo(cx - bw / 2, cy)
      ..cubicTo(cx - bw / 2, cy + bh * 1.5, cx + bw / 2, cy + bh * 1.5, cx + bw / 2, cy)
      ..close();
    canvas.drawPath(body, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEBDDCB), Color(0xFFB59C84)]).createShader(Rect.fromLTWH(cx - bw / 2, cy, bw, bh * 1.2)));
    final rim = Rect.fromCenter(center: Offset(cx, cy), width: bw, height: bh * .9);
    canvas.drawOval(rim, Paint()..color = const Color(0xFFF1E6D6));
    final inner = Rect.fromCenter(center: Offset(cx, cy + 2), width: bw * .93, height: bh * .8);
    canvas.drawOval(inner, Paint()..color = const Color(0xFF3C6B2B));
    canvas.save();
    canvas.clipPath(Path()..addOval(inner));
    final r = math.Random(5);
    const cols = [Color(0xFF4E8F3A), Color(0xFF6DB04A), Color(0xFF2F5E24), Color(0xFFD8402F), Color(0xFFF08A24), Color(0xFFF3EBD0), Color(0xFF8DBF4F)];
    for (var i = 0; i < 40; i++) {
      final a = r.nextDouble() * 2 * math.pi, d = math.sqrt(r.nextDouble()) * .95;
      final c = cols[r.nextInt(cols.length)];
      final rad = (c == const Color(0xFFD8402F) ? 11.0 : 7.0) + r.nextDouble() * 6;
      canvas.drawCircle(Offset(cx + math.cos(a) * d * inner.width / 2, cy + math.sin(a) * d * inner.height / 2), rad, Paint()..color = c);
    }
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(cx + inner.width * (.2 + i * .07), cy - inner.height * .1 + i * 7);
      canvas.rotate(-.5);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 46, height: 20), Paint()..color = const Color(0xFFB7D56A));
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 46, height: 20), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF3C6B2B));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}