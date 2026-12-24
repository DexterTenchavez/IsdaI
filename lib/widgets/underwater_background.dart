import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../services/settings/background_controller.dart';
import '../theme/app_theme.dart';

/// Underwater scene behind [child]. Color and animation come from Appearance.
class UnderwaterBackground extends StatefulWidget {
  final Widget child;
  final int fishCount;
  final int bubbleCount;

  /// Only for the preview: shows these instead of the saved choices.
  final WaterColor? color;
  final WaterMotion? motion;

  const UnderwaterBackground({
    super.key,
    required this.child,
    this.fishCount = 9,
    this.bubbleCount = 14,
    this.color,
    this.motion,
  });

  @override
  State<UnderwaterBackground> createState() => _UnderwaterBackgroundState();
}

class _UnderwaterBackgroundState extends State<UnderwaterBackground>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  late final List<_Fish> _fish;
  late final List<_Bubble> _bubbles;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(11);
    const palette = [
      Color(0xFFFFB74D),
      Color(0xFFFF7043),
      Color(0xFFFFE082),
      Color(0xFF80DEEA),
      Color(0xFFFFFFFF),
    ];

    _fish = List.generate(widget.fishCount, (i) {
      final depth = rnd.nextDouble();
      return _Fish(
        y: 0.08 + 0.84 * ((i * 0.618034) % 1.0),
        startX: rnd.nextDouble(),
        speed: 12 + 28 * depth,
        length: 34 + 46 * depth,
        facingRight: rnd.nextBool(),
        phase: rnd.nextDouble() * math.pi * 2,
        depth: depth,
        color: palette[rnd.nextInt(palette.length)],
      );
    })..sort((a, b) => a.depth.compareTo(b.depth));

    _bubbles = List.generate(widget.bubbleCount, (i) {
      return _Bubble(
        x: rnd.nextDouble(),
        start: rnd.nextDouble(),
        speed: 0.03 + rnd.nextDouble() * 0.05,
        radius: 2 + rnd.nextDouble() * 5,
        phase: rnd.nextDouble() * math.pi * 2,
      );
    });

    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMicroseconds / 1e6;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final noAnimations = MediaQuery.disableAnimationsOf(context);

    return ListenableBuilder(
      listenable: BackgroundController.instance,
      child: widget.child,
      builder: (context, child) {
        final bg = BackgroundController.instance;
        final color = widget.color ?? bg.color;
        final motion = widget.motion ?? bg.motion;
        final still = motion == WaterMotion.still;
        _ticker.muted = still || noAnimations;

        var colors =
            color.colors ?? [pal.waterTop, pal.waterMid, pal.waterBottom];
        if (isDark && color.colors != null) {
          colors = [for (final c in colors) Color.lerp(c, Colors.black, 0.45)!];
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                ),
              ),
            ),
            // The empty box keeps the screen's place in the Stack.
            still
                ? const SizedBox.shrink()
                : RepaintBoundary(
                    child: CustomPaint(
                      painter: _UnderwaterPainter(
                        _time,
                        motion == WaterMotion.fish ? _fish : const [],
                        _bubbles,
                      ),
                    ),
                  ),
            child!,
          ],
        );
      },
    );
  }
}

class _Fish {
  final double y, startX, speed, length, phase, depth;
  final bool facingRight;
  final Color color;

  const _Fish({
    required this.y,
    required this.startX,
    required this.speed,
    required this.length,
    required this.facingRight,
    required this.phase,
    required this.depth,
    required this.color,
  });

  double get wagSpeed => 4 + speed * 0.08;
}

class _Bubble {
  final double x, start, speed, radius, phase;

  const _Bubble({
    required this.x,
    required this.start,
    required this.speed,
    required this.radius,
    required this.phase,
  });
}

class _UnderwaterPainter extends CustomPainter {
  final ValueNotifier<double> time;
  final List<_Fish> fish;
  final List<_Bubble> bubbles;

  _UnderwaterPainter(this.time, this.fish, this.bubbles) : super(repaint: time);

  // Fish drawn in a unit space: length 1, nose at +x.
  static final Path _body = Path()
    ..moveTo(0.5, 0)
    ..cubicTo(0.32, -0.30, -0.08, -0.32, -0.30, -0.07)
    ..lineTo(-0.30, 0.07)
    ..cubicTo(-0.08, 0.32, 0.32, 0.30, 0.5, 0)
    ..close();
  static final Path _tail = Path()
    ..moveTo(0.02, 0)
    ..lineTo(-0.24, -0.20)
    ..quadraticBezierTo(-0.15, 0, -0.24, 0.20)
    ..close();
  static final Path _dorsal = Path()
    ..moveTo(0.14, -0.27)
    ..quadraticBezierTo(0.02, -0.52, -0.14, -0.22)
    ..close();
  static final Path _belly = Path()
    ..addOval(const Rect.fromLTWH(-0.12, 0.04, 0.5, 0.16));

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    _paintRays(canvas, size, t);
    for (final f in fish) {
      _paintFish(canvas, size, f, t);
    }
    _paintBubbles(canvas, size, t);
  }

  void _paintRays(Canvas canvas, Size size, double t) {
    final paint = Paint();
    final h = size.height * 0.8;
    for (var i = 0; i < 4; i++) {
      final x =
          size.width * (0.05 + i * 0.3) + math.sin(t * 0.25 + i * 1.7) * 24;
      final strength = 0.10 + 0.05 * math.sin(t * 0.4 + i);
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: strength),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(x - 230, 0, 290, h));
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + 56, 0)
        ..lineTo(x - 110, h)
        ..lineTo(x - 230, h)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _paintFish(Canvas canvas, Size size, _Fish f, double t) {
    const margin = 140.0;
    final travel = size.width + margin * 2;
    final dir = f.facingRight ? 1.0 : -1.0;
    final x = ((f.startX * travel + dir * f.speed * t) % travel) - margin;
    final y = f.y * size.height + math.sin(t * 0.9 + f.phase) * 8;
    final alpha = 0.22 + 0.33 * f.depth;

    Paint paintOf(Color c, double a) => Paint()..color = c.withValues(alpha: a);
    final dark = paintOf(Color.lerp(f.color, Colors.black, 0.18)!, alpha);

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(math.sin(t * 0.7 + f.phase) * 0.06);
    canvas.scale(f.length * dir, f.length);

    canvas.save();
    canvas.translate(-0.28, 0);
    canvas.rotate(math.sin(t * f.wagSpeed + f.phase) * 0.42);
    canvas.drawPath(_tail, dark);
    canvas.restore();

    canvas.drawPath(_dorsal, dark);
    canvas.drawPath(_body, paintOf(f.color, alpha));
    canvas.drawPath(
      _belly,
      paintOf(Color.lerp(f.color, Colors.white, 0.45)!, alpha * 0.8),
    );

    final eye = math.min(1.0, alpha + 0.35);
    canvas.drawCircle(
      const Offset(0.30, -0.06),
      0.045,
      paintOf(Colors.white, eye),
    );
    canvas.drawCircle(
      const Offset(0.31, -0.06),
      0.022,
      paintOf(const Color(0xFF1B2430), eye),
    );
    canvas.restore();
  }

  void _paintBubbles(Canvas canvas, Size size, double t) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final fill = Paint();
    for (final b in bubbles) {
      final progress = (b.start + t * b.speed) % 1.0;
      final y = size.height * (1 - progress);
      final x = b.x * size.width + math.sin(t * 1.1 + b.phase) * 10;
      final fade = progress > 0.85 ? (1 - progress) / 0.15 : 1.0;
      stroke.color = Colors.white.withValues(alpha: 0.35 * fade);
      fill.color = Colors.white.withValues(alpha: 0.08 * fade);
      canvas.drawCircle(Offset(x, y), b.radius, fill);
      canvas.drawCircle(Offset(x, y), b.radius, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _UnderwaterPainter old) =>
      old.fish.length != fish.length;
}
