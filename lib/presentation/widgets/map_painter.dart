import 'package:flutter/material.dart';

import '../../domain/models/position_point.dart';

class MapPainter extends CustomPainter {
  final List<PositionPoint> trail;
  final PositionPoint currentPosition;

  /// pixels por metro — controlado pelo pinch-to-zoom na tela
  final double scale;

  const MapPainter({
    required this.trail,
    required this.currentPosition,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    _drawGrid(canvas, size, center);
    _drawAxes(canvas, size, center);
    _drawTrail(canvas, center);
    _drawOrigin(canvas, center);
    _drawCurrentPosition(canvas, center);
    _drawScale(canvas, size);
    _drawNorthIndicator(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 0.5;

    for (double x = center.dx % scale; x < size.width; x += scale) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = center.dy % scale; y < size.height; y += scale) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawAxes(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.45)
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), paint);
    canvas.drawLine(
        Offset(center.dx, 0), Offset(center.dx, size.height), paint);
  }

  void _drawTrail(Canvas canvas, Offset center) {
    if (trail.length < 2) return;

    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.75)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Y é invertido: positivo (Norte) = para cima na tela
    path.moveTo(
      center.dx + trail.first.x * scale,
      center.dy - trail.first.y * scale,
    );

    for (int i = 1; i < trail.length; i++) {
      path.lineTo(
        center.dx + trail[i].x * scale,
        center.dy - trail[i].y * scale,
      );
    }

    canvas.drawPath(path, paint);
  }

  void _drawOrigin(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 8, Paint()..color = Colors.green);
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawCurrentPosition(Canvas canvas, Offset center) {
    final pos = Offset(
      center.dx + currentPosition.x * scale,
      center.dy - currentPosition.y * scale,
    );

    // Halo externo
    canvas.drawCircle(pos, 14, Paint()..color = Colors.red.withOpacity(0.2));
    // Ponto
    canvas.drawCircle(pos, 9, Paint()..color = Colors.red);
    // Borda branca
    canvas.drawCircle(
      pos,
      9,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  /// Barra de escala no canto inferior esquerdo (mostra 2 metros)
  void _drawScale(Canvas canvas, Size size) {
    const metros = 2.0;
    final pixels = metros * scale;

    final paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2;

    final y = size.height - 20.0;
    canvas.drawLine(Offset(20, y), Offset(20 + pixels, y), paint);
    canvas.drawLine(Offset(20, y - 4), Offset(20, y + 4), paint);
    canvas.drawLine(
        Offset(20 + pixels, y - 4), Offset(20 + pixels, y + 4), paint);

    final tp = TextPainter(
      text: TextSpan(
        text: '${metros.toInt()}m',
        style: const TextStyle(color: Colors.black54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, Offset(20 + pixels / 2 - tp.width / 2, y - 16));
  }

  /// N (Norte) no canto superior direito
  void _drawNorthIndicator(Canvas canvas, Size size) {
    final cx = size.width - 28.0;
    final cy = 28.0;

    canvas.drawLine(
      Offset(cx, cy + 14),
      Offset(cx, cy - 14),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 2,
    );

    final tp = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.red,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, Offset(cx - tp.width / 2, cy - 28));
  }

  @override
  bool shouldRepaint(MapPainter old) =>
      old.trail != trail ||
      old.currentPosition != currentPosition ||
      old.scale != scale;
}
