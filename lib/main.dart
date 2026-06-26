import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breezy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7BC5D6),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const BottleLetterPage(),
    );
  }
}

class BottleLetterPage extends StatefulWidget {
  const BottleLetterPage({super.key});

  @override
  State<BottleLetterPage> createState() => _BottleLetterPageState();
}

class _BottleLetterPageState extends State<BottleLetterPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waterController;
  late final TextEditingController _letterController;

  String _savedText = '';
  bool _isWriting = false;

  @override
  void initState() {
    super.initState();
    _waterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
    _letterController = TextEditingController();
  }

  @override
  void dispose() {
    _waterController.dispose();
    _letterController.dispose();
    super.dispose();
  }

  void _openLetter() {
    _letterController.text = _savedText;
    setState(() => _isWriting = true);
  }

  void _saveLetter() {
    setState(() {
      _savedText = _letterController.text;
      _isWriting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _waterController,
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: AmbientWashPainter(_waterController.value),
                ),
              ),
              Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final shortest = math.min(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    final bottleWidth = shortest.clamp(260.0, 430.0);
                    final bottleHeight = (constraints.maxHeight * 0.78).clamp(
                      420.0,
                      680.0,
                    );

                    return GestureDetector(
                      key: const Key('water-bottle'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _openLetter,
                      child: Tooltip(
                        message: 'Open letter',
                        child: SizedBox(
                          width: bottleWidth,
                          height: bottleHeight,
                          child: CustomPaint(
                            painter: WaterBottlePainter(
                              progress: _waterController.value,
                              text: _savedText,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _isWriting
                      ? LetterEditor(
                          key: const ValueKey('letter-editor'),
                          controller: _letterController,
                          onSave: _saveLetter,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class LetterEditor extends StatelessWidget {
  const LetterEditor({
    super.key,
    required this.controller,
    required this.onSave,
  });

  final TextEditingController controller;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: CustomPaint(
        painter: LetterPaperPainter(),
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, right: 22),
                  child: IconButton.filledTonal(
                    key: const Key('save-letter'),
                    tooltip: 'Save',
                    onPressed: onSave,
                    icon: const Icon(Icons.save_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.72),
                      foregroundColor: const Color(0xFF37798C),
                      fixedSize: const Size.square(52),
                    ),
                  ),
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 86, 28, 36),
                    child: TextField(
                      key: const Key('letter-input'),
                      controller: controller,
                      autofocus: true,
                      expands: true,
                      minLines: null,
                      maxLines: null,
                      cursorColor: const Color(0xFF2F7C91),
                      keyboardType: TextInputType.multiline,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(
                        color: Color(0xFF22586A),
                        fontSize: 22,
                        height: 1.75,
                        letterSpacing: 0,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AmbientWashPainter extends CustomPainter {
  AmbientWashPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        const [Color(0xFFFFFBF1), Color(0xFFE9F8F7), Color(0xFFF8EEE8)],
        const [0, 0.58, 1],
      );
    canvas.drawRect(rect, bgPaint);

    _blob(
      canvas,
      Offset(size.width * 0.18, size.height * 0.2),
      size.shortestSide * 0.26,
      const Color(0xFF9BD8E1).withValues(alpha: 0.2),
    );
    _blob(
      canvas,
      Offset(size.width * 0.82, size.height * 0.74),
      size.shortestSide * 0.24,
      const Color(0xFFFFB7A7).withValues(alpha: 0.13),
    );
    _blob(
      canvas,
      Offset(size.width * 0.72, size.height * 0.18),
      size.shortestSide * 0.18,
      const Color(0xFFC6DEC8).withValues(alpha: 0.16),
    );

    final sweepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 24
      ..color = Colors.white.withValues(alpha: 0.16)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 12);

    for (var i = 0; i < 6; i++) {
      final y = size.height * (0.15 + i * 0.15);
      final phase = progress * math.pi * 2 + i * 0.6;
      final path = Path()..moveTo(-80, y + math.sin(phase) * 8);
      for (var x = -80.0; x <= size.width + 80; x += 40) {
        path.lineTo(
          x,
          y + math.sin((x / size.width) * math.pi * 2 + phase) * 14,
        );
      }
      canvas.drawPath(path, sweepPaint);
    }
  }

  void _blob(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 24);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(AmbientWashPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class LetterPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        const [Color(0xFFEAFBFF), Color(0xFFD9F3FA), Color(0xFFEFFBFE)],
        const [0, 0.52, 1],
      );
    canvas.drawRect(rect, base);

    final wash = Paint()
      ..color = const Color(0xFF8FD3E6).withValues(alpha: 0.13)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 30);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.18, size.height * 0.18),
        width: size.width * 0.48,
        height: size.height * 0.26,
      ),
      wash,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.82, size.height * 0.86),
        width: size.width * 0.42,
        height: size.height * 0.3,
      ),
      wash..color = const Color(0xFFFFC5B8).withValues(alpha: 0.1),
    );

    final linePaint = Paint()
      ..color = const Color(0xFF76BFD2).withValues(alpha: 0.24)
      ..strokeWidth = 1;
    for (var y = 124.5; y < size.height - 32; y += 38) {
      canvas.drawLine(Offset(24, y), Offset(size.width - 24, y), linePaint);
    }

    final marginPaint = Paint()
      ..color = const Color(0xFFFF9F9A).withValues(alpha: 0.2)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      const Offset(84, 74),
      Offset(84, size.height - 28),
      marginPaint,
    );
  }

  @override
  bool shouldRepaint(LetterPaperPainter oldDelegate) => false;
}

class WaterBottlePainter extends CustomPainter {
  WaterBottlePainter({required this.progress, required this.text});

  final double progress;
  final String text;

  @override
  void paint(Canvas canvas, Size size) {
    final bottle = _bottlePath(size);
    final bounds = bottle.getBounds();

    _paintBottleGlow(canvas, bounds);
    _paintGlass(canvas, bottle, bounds);
    _paintCap(canvas, bounds);
    _paintBottleContents(canvas, bottle, bounds);
    _paintBottleOutline(canvas, bottle);
  }

  Path _bottlePath(Size size) {
    final width = size.width * 0.7;
    final height = size.height * 0.9;
    final left = (size.width - width) / 2;
    final top = size.height * 0.05;
    final right = left + width;
    final bottom = top + height;
    final cx = size.width / 2;
    final neckWidth = width * 0.26;
    final capHeight = height * 0.055;
    final neckHeight = height * 0.23;
    final shoulderY = top + height * 0.3;

    return Path()
      ..moveTo(cx - neckWidth * 0.55, top + capHeight)
      ..lineTo(cx - neckWidth * 0.52, top + neckHeight)
      ..cubicTo(
        cx - neckWidth * 0.52,
        top + neckHeight + height * 0.04,
        left + width * 0.08,
        shoulderY - height * 0.02,
        left + width * 0.08,
        shoulderY + height * 0.09,
      )
      ..lineTo(left + width * 0.1, bottom - height * 0.08)
      ..quadraticBezierTo(
        left + width * 0.1,
        bottom,
        left + width * 0.22,
        bottom,
      )
      ..lineTo(right - width * 0.22, bottom)
      ..quadraticBezierTo(
        right - width * 0.1,
        bottom,
        right - width * 0.1,
        bottom - height * 0.08,
      )
      ..lineTo(right - width * 0.08, shoulderY + height * 0.09)
      ..cubicTo(
        right - width * 0.08,
        shoulderY - height * 0.02,
        cx + neckWidth * 0.52,
        top + neckHeight + height * 0.04,
        cx + neckWidth * 0.52,
        top + neckHeight,
      )
      ..lineTo(cx + neckWidth * 0.55, top + capHeight)
      ..close();
  }

  void _paintBottleGlow(Canvas canvas, Rect bounds) {
    final glowPaint = Paint()
      ..color = const Color(0xFF8DD9EA).withValues(alpha: 0.16)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 28);
    canvas.drawOval(bounds.inflate(24), glowPaint);
  }

  void _paintGlass(Canvas canvas, Path bottle, Rect bounds) {
    canvas.save();
    canvas.clipPath(bottle);
    final glassPaint = Paint()
      ..shader = ui.Gradient.linear(
        bounds.topLeft,
        bounds.bottomRight,
        [
          Colors.white.withValues(alpha: 0.62),
          const Color(0xFFCBEFF7).withValues(alpha: 0.3),
          const Color(0xFF78C9D9).withValues(alpha: 0.22),
        ],
        const [0, 0.56, 1],
      );
    canvas.drawRect(bounds, glassPaint);

    final bloomPaint = Paint()
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 16)
      ..color = Colors.white.withValues(alpha: 0.2);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bounds.left + bounds.width * 0.35, bounds.top + 90),
        width: bounds.width * 0.42,
        height: bounds.height * 0.28,
      ),
      bloomPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bounds.right - bounds.width * 0.26, bounds.bottom - 95),
        width: bounds.width * 0.38,
        height: bounds.height * 0.2,
      ),
      bloomPaint..color = const Color(0xFF75CFE0).withValues(alpha: 0.16),
    );
    canvas.restore();
  }

  void _paintCap(Canvas canvas, Rect bounds) {
    final capWidth = bounds.width * 0.24;
    final capRect = Rect.fromCenter(
      center: Offset(bounds.center.dx, bounds.top + bounds.height * 0.035),
      width: capWidth,
      height: bounds.height * 0.065,
    );
    final capPaint = Paint()
      ..shader = ui.Gradient.linear(
        capRect.topLeft,
        capRect.bottomRight,
        const [Color(0xFFEAF8FA), Color(0xFF9FD3DD)],
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(capRect, const Radius.circular(14)),
      capPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(capRect, const Radius.circular(14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF579BAA).withValues(alpha: 0.28),
    );
  }

  void _paintBottleContents(Canvas canvas, Path bottle, Rect bounds) {
    canvas.save();
    canvas.clipPath(bottle);

    _paintWaterBody(canvas, bounds);
    if (text.trim().isNotEmpty) {
      _paintSavedText(canvas, bounds);
    }
    _paintWashStrokes(canvas, bounds);
    _paintBubbles(canvas, bounds);

    canvas.restore();
  }

  void _paintWaterBody(Canvas canvas, Rect bounds) {
    final waterTop = bounds.top + bounds.height * 0.36;
    final wavePath = Path();
    final phase = progress * math.pi * 2;
    final sampleCount = 64;

    for (var i = 0; i <= sampleCount; i++) {
      final t = i / sampleCount;
      final x = ui.lerpDouble(bounds.left - 20, bounds.right + 20, t)!;
      final y =
          waterTop +
          math.sin(t * math.pi * 4 + phase) * 9 +
          math.sin(t * math.pi * 8 - phase * 0.7) * 3;
      if (i == 0) {
        wavePath.moveTo(x, y);
      } else {
        wavePath.lineTo(x, y);
      }
    }
    wavePath
      ..lineTo(bounds.right + 20, bounds.bottom + 20)
      ..lineTo(bounds.left - 20, bounds.bottom + 20)
      ..close();

    final waterPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(bounds.center.dx, waterTop),
        bounds.bottomCenter,
        [
          const Color(0xFFBFEFF8).withValues(alpha: 0.58),
          const Color(0xFF63C4D8).withValues(alpha: 0.5),
          const Color(0xFF2690AA).withValues(alpha: 0.32),
        ],
        const [0, 0.58, 1],
      );
    canvas.drawPath(wavePath, waterPaint);

    final whiteFoam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.36)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 1.4);
    final foamPath = Path();
    for (var i = 0; i <= sampleCount; i++) {
      final t = i / sampleCount;
      final x = ui.lerpDouble(bounds.left + 8, bounds.right - 8, t)!;
      final y =
          waterTop +
          math.sin(t * math.pi * 4 + phase) * 9 +
          math.sin(t * math.pi * 8 - phase * 0.7) * 3;
      if (i == 0) {
        foamPath.moveTo(x, y);
      } else {
        foamPath.lineTo(x, y);
      }
    }
    canvas.drawPath(foamPath, whiteFoam);
  }

  void _paintSavedText(Canvas canvas, Rect bounds) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF164E60).withValues(alpha: 0.22),
          fontSize: (bounds.width * 0.085).clamp(18.0, 30.0),
          height: 1.45,
          letterSpacing: 0,
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 8,
      ellipsis: '...',
    )..layout(maxWidth: bounds.width * 0.62);

    final offset = Offset(
      bounds.center.dx - textPainter.width / 2,
      bounds.top + bounds.height * 0.48 - textPainter.height / 2,
    );
    textPainter.paint(canvas, offset);
  }

  void _paintWashStrokes(Canvas canvas, Rect bounds) {
    final phase = progress * math.pi * 2;
    for (var i = 0; i < 5; i++) {
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 14 + i * 2
        ..color = (i.isEven ? Colors.white : const Color(0xFF9CE3EF))
            .withValues(alpha: i.isEven ? 0.2 : 0.16)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 7);

      final yBase = bounds.top + bounds.height * (0.42 + i * 0.1);
      final path = Path();
      for (var step = 0; step <= 28; step++) {
        final t = step / 28;
        final x = ui.lerpDouble(bounds.left + 18, bounds.right - 18, t)!;
        final drift = math.sin(t * math.pi * 2 + phase + i) * 18;
        final y = yBase + drift + math.sin(phase * 0.45 + i) * 8;
        if (step == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  void _paintBubbles(Canvas canvas, Rect bounds) {
    final bubblePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.28);

    for (var i = 0; i < 12; i++) {
      final seed = i * 0.137;
      final x = bounds.left + bounds.width * (0.24 + ((seed * 7) % 0.52));
      final cycle = (progress + seed) % 1;
      final y = ui.lerpDouble(
        bounds.bottom - bounds.height * 0.12,
        bounds.top + bounds.height * 0.42,
        cycle,
      )!;
      final radius = 2.5 + (i % 4) * 1.4;
      canvas.drawCircle(
        Offset(x + math.sin(cycle * math.pi * 2 + i) * 8, y),
        radius,
        bubblePaint,
      );
    }
  }

  void _paintBottleOutline(Canvas canvas, Path bottle) {
    canvas.drawPath(
      bottle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF5EAEBE).withValues(alpha: 0.34)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 1.6),
    );
    canvas.drawPath(
      bottle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.64),
    );
  }

  @override
  bool shouldRepaint(WaterBottlePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.text != text;
  }
}
