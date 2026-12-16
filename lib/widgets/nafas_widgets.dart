import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

const kGlow = Color(0xFF7FE7F5);
const kViolet = Color(0xFF9B7BFF);
const double kSlot = 46; // width of one letter slot in the NAFAS wordmark
const double kFont = 40;

/// Maps t from [a,b] to [0,1] (clamped).
double seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

// ---------------- Background: deep gradient + drifting dust ----------------
class NafasBackground extends StatefulWidget {
  final Widget child;
  const NafasBackground({super.key, required this.child});
  @override
  State<NafasBackground> createState() => _NafasBackgroundState();
}

class _NafasBackgroundState extends State<NafasBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 40))
        ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => CustomPaint(painter: _BgPainter(_c.value))),
          ),
        ),
        Positioned.fill(child: widget.child),
      ]);
}

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);
  static final _rnd = math.Random(3);
  static final List<List<double>> _dots = List.generate(
      46,
      (_) => [
            _rnd.nextDouble(),
            _rnd.nextDouble(),
            0.6 + _rnd.nextDouble() * 1.8,
            _rnd.nextDouble() * 6.28,
            _rnd.nextDouble()
          ]);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
        r,
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF03050A),
                Color(0xFF0B0A20),
                Color(0xFF050A12)
              ]).createShader(r));
    void glow(Offset c, double rad, Color col) => canvas.drawCircle(
        c,
        rad,
        Paint()
          ..shader = RadialGradient(colors: [col, Colors.transparent])
              .createShader(Rect.fromCircle(center: c, radius: rad)));
    glow(Offset(size.width * .9, size.height * .08), size.width * .8,
        kViolet.withOpacity(.16));
    glow(Offset(size.width * .05, size.height * .95), size.width * .7,
        kGlow.withOpacity(.07));
    for (final d in _dots) {
      final fi = (d[4] * 3).floor() + 1;
      final x = d[0] * size.width + math.sin(t * 2 * math.pi * fi + d[3]) * 10;
      final y = ((d[1] - t * 2) % 1.0) * size.height;
      final a =
          .2 + .35 * (.5 + .5 * math.sin(t * 2 * math.pi * fi * 3 + d[3]));
      canvas.drawCircle(Offset(x, y), d[2],
          Paint()..color = Colors.white.withOpacity(a * .6));
    }
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) => old.t != t;
}

// ---------------- Wordmark ----------------
class NafasLetter extends StatelessWidget {
  final String ch;
  final double weightT; // 0 = bold, 1 = thin
  final double glow;
  const NafasLetter(this.ch, {super.key, this.weightT = 1, this.glow = .25});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: kSlot,
        height: 48,
        child: Center(
          child: Text(ch,
              style: TextStyle(
                color: Colors.white,
                fontSize: 44 + (kFont - 44) * weightT,
                fontWeight:
                    FontWeight.lerp(FontWeight.w800, FontWeight.w300, weightT),
                height: 1.0,
                shadows: [
                  Shadow(
                      color: kGlow.withOpacity(glow.clamp(0.0, 1.0)),
                      blurRadius: 18)
                ],
              )),
        ),
      );
}

class NafasWordmark extends StatelessWidget {
  const NafasWordmark({super.key});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (final c in 'NAFAS'.split('')) NafasLetter(c)],
      );
}

// ---------------- Glass card ----------------
class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({super.key, required this.child});
  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _EdgePainter(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(.09),
                      Colors.white.withOpacity(.02)
                    ]),
                border: Border.all(color: Colors.white.withOpacity(.08)),
              ),
              child: child,
            ),
          ),
        ),
      );
}

class _EdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr =
        RRect.fromRectAndRadius(rect, const Radius.circular(30)).deflate(.8);
    final shader = SweepGradient(
      colors: [
        Colors.transparent,
        Colors.transparent,
        kGlow,
        Colors.transparent,
        Colors.transparent,
        kGlow,
        Colors.transparent,
        Colors.transparent
      ],
      stops: const [0, .24, .37, .50, .74, .87, .98, 1],
    ).createShader(rect);
    canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = shader);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ---------------- Inputs / buttons ----------------
OutlineInputBorder _b(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(28),
    borderSide: BorderSide(color: c, width: w));

class NafasField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final VoidCallback? onToggle;
  final String? Function(String?)? validator;
  final TextInputType? type;
  const NafasField(
      {super.key,
      required this.controller,
      required this.hint,
      this.obscure = false,
      this.onToggle,
      this.validator,
      this.type});
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: type,
        validator: validator,
        cursorColor: kGlow,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0x99070B12),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
          suffixIcon: onToggle == null
              ? null
              : IconButton(
                  icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white54,
                      size: 20),
                  onPressed: onToggle),
          border: _b(Colors.white.withOpacity(.07)),
          enabledBorder: _b(Colors.white.withOpacity(.07)),
          focusedBorder: _b(kGlow.withOpacity(.85), 1.3),
          errorBorder: _b(Colors.redAccent.withOpacity(.7)),
          focusedErrorBorder: _b(Colors.redAccent, 1.3),
          errorStyle: TextStyle(color: Colors.redAccent.shade100),
        ),
      );
}

class GlowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const GlowButton({super.key, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
                colors: [Color(0xFF5A6068), Color(0xFF1F232A)]),
            border: Border.all(color: Colors.white.withOpacity(.12)),
            boxShadow: [
              BoxShadow(
                  color: kGlow.withOpacity(.18),
                  blurRadius: 18,
                  offset: const Offset(0, 4))
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: Stack(alignment: Alignment.center, children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16)),
              const Positioned(
                  right: 22,
                  child:
                      Icon(Icons.north_east, size: 16, color: Colors.white70)),
            ]),
          ),
        ),
      );
}

class RolePills extends StatelessWidget {
  final String role;
  final ValueChanged<String> onChanged;
  const RolePills({super.key, required this.role, required this.onChanged});
  @override
  Widget build(BuildContext context) => Row(children: [
        for (final r in const ['Patient', 'Therapist']) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color:
                      role == r ? kGlow.withOpacity(.10) : Colors.transparent,
                  border: Border.all(
                      color: role == r
                          ? kGlow.withOpacity(.8)
                          : Colors.white.withOpacity(.10)),
                ),
                child: Text(r,
                    style: TextStyle(
                        color: role == r ? kGlow : Colors.white54,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          if (r == 'Patient') const SizedBox(width: 10),
        ]
      ]);
}
