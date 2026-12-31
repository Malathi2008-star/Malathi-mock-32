import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class PetThemedBackground extends StatelessWidget {
  const PetThemedBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  static const String assetPath = 'assets/images/petready_bg.jpg';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1F1815),
              Color(0xFF1C2626),
              Color(0xFF281C17),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF3E6),
              Color(0xFFFFE5D1),
              Color(0xFFD9EFEC),
            ],
          );

    final scrimGradient = isDark
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF14100E).withValues(alpha: 0.68),
              const Color(0xFF14100E).withValues(alpha: 0.56),
              const Color(0xFF14100E).withValues(alpha: 0.72),
            ],
          )
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFFF7EF).withValues(alpha: 0.42),
              const Color(0xFFFFF2E5).withValues(alpha: 0.24),
              const Color(0xFF1F4E4C).withValues(alpha: 0.28),
            ],
          );

    final pawColor = isDark
        ? const Color(0xFFFFB296).withValues(alpha: 0.09)
        : const Color(0xFFE06D44).withValues(alpha: 0.06);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: baseGradient)),
        Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox.shrink();
          },
        ),
        DecoratedBox(decoration: BoxDecoration(gradient: scrimGradient)),
        IgnorePointer(
          child: CustomPaint(
            painter: PawPatternPainter(color: pawColor),
          ),
        ),
        child,
      ],
    );
  }
}

class PawPatternPainter extends CustomPainter {
  const PawPatternPainter({required this.color});

  final Color color;

  static const List<_PawPlacement> _paws = [
    _PawPlacement(xFactor: 0.10, yFactor: 0.10, size: 30, angleDeg: -22),
    _PawPlacement(xFactor: 0.24, yFactor: 0.06, size: 20, angleDeg: 14),
    _PawPlacement(xFactor: 0.88, yFactor: 0.12, size: 34, angleDeg: 28),
    _PawPlacement(xFactor: 0.78, yFactor: 0.22, size: 20, angleDeg: -16),
    _PawPlacement(xFactor: 0.08, yFactor: 0.48, size: 26, angleDeg: 18),
    _PawPlacement(xFactor: 0.92, yFactor: 0.52, size: 28, angleDeg: -24),
    _PawPlacement(xFactor: 0.14, yFactor: 0.88, size: 32, angleDeg: -14),
    _PawPlacement(xFactor: 0.86, yFactor: 0.84, size: 30, angleDeg: 22),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final paw in _paws) {
      _drawPaw(
        canvas,
        paint,
        Offset(size.width * paw.xFactor, size.height * paw.yFactor),
        paw.size,
        paw.angleDeg * math.pi / 180,
      );
    }
  }

  void _drawPaw(
    Canvas canvas,
    Paint paint,
    Offset center,
    double scale,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    // Main pad
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, scale * 0.18),
        width: scale * 0.72,
        height: scale * 0.56,
      ),
      paint,
    );

    // Four toe pads
    final toes = [
      Offset(-scale * 0.36, -scale * 0.20),
      Offset(-scale * 0.14, -scale * 0.38),
      Offset(scale * 0.14, -scale * 0.38),
      Offset(scale * 0.36, -scale * 0.20),
    ];
    for (final toe in toes) {
      canvas.drawOval(
        Rect.fromCenter(
          center: toe,
          width: scale * 0.24,
          height: scale * 0.30,
        ),
        paint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PawPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _PawPlacement {
  const _PawPlacement({
    required this.xFactor,
    required this.yFactor,
    required this.size,
    required this.angleDeg,
  });

  final double xFactor;
  final double yFactor;
  final double size;
  final double angleDeg;
}
