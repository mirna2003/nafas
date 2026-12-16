import 'package:flutter/material.dart';
import '../../widgets/nafas_widgets.dart';
import 'flex_controller.dart';

const kAmber = Color(0xFFF6C560);
const kAmberDeep = Color(0xFFE8A93A);
const kHeading =
    TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700);
const kSub = TextStyle(color: Colors.white54, fontSize: 12.5);

/// NAFAS dark gradient + dust + glowing side triangles.
class FlexBackground extends StatelessWidget {
  final Widget child;
  const FlexBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) => NafasBackground(
        child: Stack(children: [
          const Positioned.fill(
              child:
                  IgnorePointer(child: CustomPaint(painter: _SideTriangles()))),
          child,
        ]),
      );
}

class _SideTriangles extends CustomPainter {
  const _SideTriangles();
  @override
  void paint(Canvas canvas, Size s) {
    void tri(Offset c, double r, Color col) {
      final p = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * .866, c.dy + r * .5)
        ..lineTo(c.dx - r * .866, c.dy + r * .5)
        ..close();
      canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..color = col.withOpacity(.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
      canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = col.withOpacity(.6));
    }

    tri(Offset(-30, s.height * .62), 150, kAmber);
    tri(Offset(s.width + 30, s.height * .55), 150, kGlow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class FlexCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? edge;
  const FlexCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.edge});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(.09),
                Colors.white.withOpacity(.03)
              ]),
          border: Border.all(
              color: edge == null
                  ? Colors.white.withOpacity(.10)
                  : edge!.withOpacity(.5)),
          boxShadow: edge == null
              ? null
              : [BoxShadow(color: edge!.withOpacity(.16), blurRadius: 18)],
        ),
        child: child,
      );
}

class FlexHeader extends StatelessWidget {
  final String title, subtitle;
  final VoidCallback onBack;
  final FlexibilityController controller;
  const FlexHeader(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.onBack,
      required this.controller});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Row(children: [
          IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white70, size: 20)),
          Expanded(
            child: Column(children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ]),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (_, __) => IconButton(
                onPressed: controller.toggleSound,
                icon: Icon(
                    controller.soundOn
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    color: Colors.white70)),
          ),
        ]),
      );
}

class FlexChip extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;
  const FlexChip(this.text, {super.key, this.icon, this.color = kAmber});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: color.withOpacity(.12),
            border: Border.all(color: color.withOpacity(.5))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5)
          ],
          Flexible(
              child: Text(text,
                  style: TextStyle(
                      color: color,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600))),
        ]),
      );
}

class AmberButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  const AmberButton(
      {super.key, required this.label, required this.onTap, this.icon});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient:
                const LinearGradient(colors: [Color(0xFFFFD98A), kAmberDeep]),
            boxShadow: [
              BoxShadow(color: kAmber.withOpacity(.35), blurRadius: 20)
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  Icon(icon, color: const Color(0xFF2A1D00), size: 20),
                  const SizedBox(width: 8)
                ],
                Flexible(
                    child: Text(label,
                        style: const TextStyle(
                            color: Color(0xFF2A1D00),
                            fontWeight: FontWeight.w700,
                            fontSize: 16))),
              ]),
            ),
          ),
        ),
      );
}

const _ghostText =
    TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14.5);
BoxDecoration _ghostDeco() => BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    color: Colors.white.withOpacity(.06),
    border: Border.all(color: Colors.white.withOpacity(.12)));

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const GhostButton({super.key, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          width: double.infinity,
          height: 50,
          decoration: _ghostDeco(),
          child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Center(child: Text(label, style: _ghostText))),
        ),
      );
}

/// One pill split in two actions, e.g. "Pause Session | Skip to Next".
class SplitButton extends StatelessWidget {
  final String left, right;
  final VoidCallback? onLeft, onRight;
  const SplitButton(
      {super.key,
      required this.left,
      required this.right,
      this.onLeft,
      this.onRight});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          width: double.infinity,
          height: 50,
          decoration: _ghostDeco(),
          child: Row(children: [
            Expanded(
                child: InkWell(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(14)),
                    onTap: onLeft,
                    child: Center(
                        child: Text(left,
                            style: _ghostText.copyWith(
                                color: onLeft == null
                                    ? Colors.white30
                                    : Colors.white))))),
            Container(width: 1, height: 24, color: Colors.white24),
            Expanded(
                child: InkWell(
                    borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(14)),
                    onTap: onRight,
                    child: Center(child: Text(right, style: _ghostText)))),
          ]),
        ),
      );
}

/// Celebration screen shown at the end of each game.
class SessionSummary extends StatelessWidget {
  final String title, subtitle, otherLabel;
  final List<(String, String)> stats;
  final VoidCallback onHub, onOther;
  const SessionSummary(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.stats,
      required this.onHub,
      required this.onOther,
      required this.otherLabel});
  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [kAmber.withOpacity(.35), Colors.transparent]),
                  border: Border.all(color: kAmber, width: 2),
                ),
                child: const Icon(Icons.workspace_premium_rounded,
                    size: 66, color: kAmber),
              ),
            ),
            const SizedBox(height: 22),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
            const SizedBox(height: 24),
            Row(children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: FlexCard(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(children: [
                      Text(stats[i].$2,
                          style: const TextStyle(
                              color: kAmber,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      Text(stats[i].$1, style: kSub),
                    ]),
                  ),
                ),
              ]
            ]),
            const SizedBox(height: 28),
            AmberButton(
                label: 'Back to Flexibility hub',
                icon: Icons.grid_view_rounded,
                onTap: onHub),
            const SizedBox(height: 12),
            GhostButton(label: otherLabel, onTap: onOther),
          ]),
        ),
      );
}
