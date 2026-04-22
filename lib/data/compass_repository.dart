import 'package:flutter_compass/flutter_compass.dart';

class CompassRepository {
  /// Stream de leituras da bússola.
  /// CompassEvent.heading: graus em relação ao Norte magnético (0–360).
  /// Retorna null se o dispositivo não tiver magnetômetro.
  Stream<CompassEvent>? get stream => FlutterCompass.events;
}
