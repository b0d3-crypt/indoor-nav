import 'package:sensors_plus/sensors_plus.dart';

class AccelerometerRepository {
  /// Stream de leituras do acelerômetro (x, y, z em m/s²).
  /// SensorInterval.game = ~20ms entre leituras → mais responsivo para o primeiro passo.
  Stream<AccelerometerEvent> get stream => accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      );
}
