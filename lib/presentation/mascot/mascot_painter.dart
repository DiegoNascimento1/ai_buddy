import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Desenha o mascote do AI Buddy: um bloquinho arredondado de argila com
/// olhos, bochechas, boca e uma estrela (mesmo personagem do ícone do app).
///
/// Tudo vetorial — escala sem perder nitidez e não depende de imagens.
class MascotPainter extends CustomPainter {
  const MascotPainter({required this.mouthOpen, required this.blink});

  /// 0 = boca fechada (sorriso) … 1 = boca totalmente aberta (falando).
  final double mouthOpen;

  /// 0 = olhos abertos … 1 = olhos fechados (piscando).
  final double blink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final origin = Offset((size.width - s) / 2, (size.height - s) / 2);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.14, s * 0.16, s * 0.72, s * 0.70),
      Radius.circular(s * 0.22),
    );

    // sombra
    canvas.drawRRect(body.shift(Offset(s * 0.03, s * 0.04)), Paint()..color = AppColors.shadow.withValues(alpha: 0.18));

    // corpo com gradiente
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.clayLight, AppColors.clayDark],
        ).createShader(body.outerRect),
    );

    _eyes(canvas, s);
    _cheeks(canvas, s);
    _mouth(canvas, s);
    _spark(canvas, Offset(s * 0.76, s * 0.22), s * 0.11);

    canvas.restore();
  }

  void _eyes(Canvas canvas, double s) {
    final white = Paint()..color = Colors.white;
    final pupil = Paint()..color = AppColors.ink;
    final shine = Paint()..color = Colors.white;
    final open = (1 - blink).clamp(0.08, 1.0);
    for (final cx in [s * 0.37, s * 0.63]) {
      final center = Offset(cx, s * 0.46);
      canvas.drawOval(Rect.fromCenter(center: center, width: s * 0.15, height: s * 0.18 * open), white);
      if (open > 0.3) {
        canvas.drawCircle(center + Offset(0, s * 0.01), s * 0.045, pupil);
        canvas.drawCircle(center + Offset(s * 0.015, -s * 0.012), s * 0.012, shine);
      }
    }
  }

  void _cheeks(Canvas canvas, double s) {
    final cheek = Paint()..color = AppColors.cheek.withValues(alpha: 0.45);
    for (final cx in [s * 0.30, s * 0.70]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, s * 0.55), width: s * 0.09, height: s * 0.06), cheek);
    }
  }

  void _mouth(Canvas canvas, double s) {
    final center = Offset(s * 0.5, s * 0.64);
    if (mouthOpen > 0.05) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: s * 0.13, height: s * 0.03 + s * 0.08 * mouthOpen),
        Paint()..color = AppColors.mouthOpen,
      );
      return;
    }
    final smile = Path()
      ..moveTo(center.dx - s * 0.12, center.dy - s * 0.02)
      ..quadraticBezierTo(center.dx, center.dy + s * 0.05, center.dx + s * 0.12, center.dy - s * 0.02);
    canvas.drawPath(
      smile,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..strokeCap = StrokeCap.round,
    );
  }

  void _spark(Canvas canvas, Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final radius = i.isEven ? r : r * 0.32;
      final p = c + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = AppColors.spark);
  }

  @override
  bool shouldRepaint(MascotPainter old) => old.mouthOpen != mouthOpen || old.blink != blink;
}
