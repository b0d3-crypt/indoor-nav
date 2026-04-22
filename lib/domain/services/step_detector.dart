import 'dart:math';

class StepDetector {
  /// Threshold de aceleração dinâmica em m/s² acima da linha de base gravitacional.
  /// Valores típicos: 1.0–2.0. Aumente se detectar passos fantasmas.
  final double threshold;

  /// Tempo mínimo em ms entre dois passos consecutivos.
  final int cooldownMs;

  /// Coeficiente do filtro passa-baixa para estimar a gravidade (0–1).
  /// Mais próximo de 1 = adapta mais devagar → melhor para separar gravidade dos passos.
  /// Com gameInterval (20ms): alpha=0.96 → constante de tempo ≈ 500ms (ideal para passos).
  final double alpha;

  // Estimativa da magnitude da gravidade (auto-ajusta à orientação do telefone)
  double _gravity = 9.81;
  bool _peakDetected = false;
  DateTime _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);

  StepDetector({
    this.threshold = 1.2,
    this.cooldownMs = 250,
    this.alpha = 0.96,
  });

  /// Recebe leituras x, y, z do acelerômetro (com gravidade) em m/s².
  /// Retorna true quando um passo é detectado.
  bool update(double x, double y, double z) {
    final magnitude = sqrt(x * x + y * y + z * z);

    // Filtro passa-baixa: estima a componente gravitacional
    _gravity = alpha * _gravity + (1.0 - alpha) * magnitude;

    // Aceleração dinâmica = desvio em relação à gravidade estimada
    final dynAccel = magnitude - _gravity;

    // Borda de subida: aceleração dinâmica ultrapassa o threshold → pico detectado
    if (dynAccel > threshold && !_peakDetected) {
      _peakDetected = true;
    }

    // Borda de descida: aceleração volta abaixo de zero após o pico → passo completo
    if (dynAccel < 0.0 && _peakDetected) {
      _peakDetected = false;
      final now = DateTime.now();
      if (now.difference(_lastStepTime).inMilliseconds > cooldownMs) {
        _lastStepTime = now;
        return true; // passo detectado
      }
    }

    return false;
  }

  void reset() {
    _gravity = 9.81;
    _peakDetected = false;
    _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);
  }
}
