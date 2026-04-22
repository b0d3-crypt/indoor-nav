import 'dart:math';

import '../models/position_point.dart';

class DeadReckoningService {
  /// Comprimento estimado de cada passo em metros.
  /// Padrão: 0.75m. Ajuste medindo 10 passos reais e calculando a média.
  final double stepLength;

  DeadReckoningService({this.stepLength = 0.75});

  /// Retorna nova posição deslocada [stepLength] metros na direção [headingDegrees].
  ///
  /// headingDegrees: 0 = Norte, 90 = Leste, 180 = Sul, 270 = Oeste
  PositionPoint calculateNewPosition({
    required PositionPoint currentPosition,
    required double headingDegrees,
  }) {
    final rad = headingDegrees * (pi / 180.0);

    // sin(heading) = componente X (Leste/Oeste)
    // cos(heading) = componente Y (Norte/Sul)
    final dx = stepLength * sin(rad);
    final dy = stepLength * cos(rad);

    return PositionPoint(
      x: currentPosition.x + dx,
      y: currentPosition.y + dy,
      timestamp: DateTime.now(),
    );
  }
}
