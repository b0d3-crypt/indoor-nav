import 'dart:math';

class PositionPoint {
  final double x;
  final double y;
  final DateTime timestamp;

  const PositionPoint({
    required this.x,
    required this.y,
    required this.timestamp,
  });

  static PositionPoint get origin => PositionPoint(
        x: 0,
        y: 0,
        timestamp: DateTime.now(),
      );

  double distanceTo(PositionPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return sqrt(dx * dx + dy * dy);
  }

  @override
  String toString() =>
      'PositionPoint(x: ${x.toStringAsFixed(2)}, y: ${y.toStringAsFixed(2)})';
}
