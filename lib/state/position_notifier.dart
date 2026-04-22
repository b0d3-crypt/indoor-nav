import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/accelerometer_repository.dart';
import '../data/compass_repository.dart';
import '../domain/models/position_point.dart';
import '../domain/services/dead_reckoning_service.dart';
import '../domain/services/step_detector.dart';

class PositionNotifier extends ChangeNotifier {
  final AccelerometerRepository accelerometerRepository;
  final CompassRepository compassRepository;
  final StepDetector stepDetector;
  final DeadReckoningService deadReckoningService;

  PositionPoint _currentPosition = PositionPoint.origin;
  final List<PositionPoint> _trail = [];
  double _currentHeading = 0.0;
  bool _isTracking = false;
  int _stepCount = 0;

  StreamSubscription? _accelerometerSub;
  StreamSubscription? _compassSub;

  PositionPoint get currentPosition => _currentPosition;
  List<PositionPoint> get trail => List.unmodifiable(_trail);
  double get currentHeading => _currentHeading;
  bool get isTracking => _isTracking;
  int get stepCount => _stepCount;

  PositionNotifier({
    required this.accelerometerRepository,
    required this.compassRepository,
    required this.stepDetector,
    required this.deadReckoningService,
  });

  /// Marca a posição atual como origem (0,0) e começa a rastrear.
  void startTracking() {
    if (_isTracking) return;

    _isTracking = true;
    _currentPosition = PositionPoint.origin;
    _trail.clear();
    _trail.add(_currentPosition);
    _stepCount = 0;
    stepDetector.reset();

    // Assina a bússola — apenas atualiza o heading, sem notificar a UI
    // (alta frequência, não precisa redesenhar o mapa a cada leitura)
    _compassSub = compassRepository.stream?.listen((event) {
      if (event.heading != null) {
        _currentHeading = event.heading!;
      }
    });

    // Assina o acelerômetro — detecta passos e atualiza a posição
    _accelerometerSub = accelerometerRepository.stream.listen((event) {
      if (!_isTracking) return;

      final stepDetected = stepDetector.update(event.x, event.y, event.z);

      if (stepDetected) {
        _stepCount++;
        _currentPosition = deadReckoningService.calculateNewPosition(
          currentPosition: _currentPosition,
          headingDegrees: _currentHeading,
        );
        _trail.add(_currentPosition);
        notifyListeners(); // redesenha o mapa apenas a cada passo
      }
    });

    notifyListeners();
  }

  void stopTracking() {
    _isTracking = false;
    _accelerometerSub?.cancel();
    _compassSub?.cancel();
    notifyListeners();
  }

  void reset() {
    stopTracking();
    _currentPosition = PositionPoint.origin;
    _trail.clear();
    _stepCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _compassSub?.cancel();
    super.dispose();
  }
}
