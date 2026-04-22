import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../state/position_notifier.dart';
import '../widgets/control_panel.dart';
import '../widgets/map_painter.dart';
import '../widgets/sensor_overlay.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _permissionsGranted = false;
  String _statusMessage = 'Verificando permissões...';

  /// Escala: pixels por metro. Pinch-to-zoom altera esse valor.
  double _scale = 60.0;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final statuses = await [
      Permission.activityRecognition,
      Permission.sensors,
    ].request();

    final granted = statuses.values.every(
      (s) => s == PermissionStatus.granted || s == PermissionStatus.limited,
    );

    setState(() {
      _permissionsGranted = granted;
      _statusMessage = granted
          ? 'Sensores prontos'
          : 'Permissão negada. Habilite nas configurações do app.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IndoorNav'),
        centerTitle: true,
        actions: [
          Consumer<PositionNotifier>(
            builder: (_, notifier, __) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.sensors,
                color: notifier.isTracking ? Colors.green : Colors.grey,
              ),
            ),
          ),
        ],
      ),
      body: _permissionsGranted ? _buildMap() : _buildPermissionError(),
    );
  }

  Widget _buildMap() {
    return Column(
      children: [
        Expanded(
          child: Consumer<PositionNotifier>(
            builder: (_, notifier, __) {
              return GestureDetector(
                onScaleUpdate: (details) {
                  setState(() {
                    _scale = (_scale * details.scale).clamp(20.0, 200.0);
                  });
                },
                child: Stack(
                  children: [
                    Container(
                      color: Colors.grey[100],
                      child: CustomPaint(
                        painter: MapPainter(
                          trail: notifier.trail,
                          currentPosition: notifier.currentPosition,
                          scale: _scale,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    if (notifier.isTracking) const SensorOverlay(),
                  ],
                ),
              );
            },
          ),
        ),
        const ControlPanel(),
      ],
    );
  }

  Widget _buildPermissionError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sensors_off, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            Text(_statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _requestPermissions,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
