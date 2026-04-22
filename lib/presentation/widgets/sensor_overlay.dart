import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/compass_repository.dart';
import '../../state/position_notifier.dart';

/// Overlay exibido sobre o mapa com bússola em tempo real e contador de passos
/// com animação de pulso a cada passo detectado.
class SensorOverlay extends StatefulWidget {
  const SensorOverlay({super.key});

  @override
  State<SensorOverlay> createState() => _SensorOverlayState();
}

class _SensorOverlayState extends State<SensorOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  int _lastStepCount = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _triggerPulse() {
    _pulseController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PositionNotifier>(
      builder: (_, notifier, __) {
        // Dispara animação de pulso a cada novo passo
        if (notifier.stepCount != _lastStepCount) {
          _lastStepCount = notifier.stepCount;
          WidgetsBinding.instance.addPostFrameCallback((_) => _triggerPulse());
        }

        return Positioned(
          top: 12,
          right: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // ── Bússola em tempo real ──────────────────────────────────
              StreamBuilder(
                stream: context.read<CompassRepository>().stream,
                builder: (context, snapshot) {
                  final heading = snapshot.data?.heading ?? 0.0;
                  return _CompassCard(heading: heading);
                },
              ),
              const SizedBox(height: 8),
              // ── Contador de passos com pulso ──────────────────────────
              _StepCard(
                stepCount: notifier.stepCount,
                pulseAnim: _pulseAnim,
                isTracking: notifier.isTracking,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget da bússola
// ─────────────────────────────────────────────────────────────────────────────
class _CompassCard extends StatelessWidget {
  final double heading;

  const _CompassCard({required this.heading});

  String _cardinalLabel(double h) {
    const dirs = ['N', 'NE', 'L', 'SE', 'S', 'SO', 'O', 'NO'];
    return dirs[((h + 22.5) / 45).floor() % 8];
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return _Card(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Agulha da bússola
          Transform.rotate(
            angle: -heading * pi / 180.0,
            child: Icon(Icons.navigation, color: color, size: 22),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${heading.toStringAsFixed(1)}°',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  height: 1.1,
                ),
              ),
              Text(
                _cardinalLabel(heading),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget do contador de passos
// ─────────────────────────────────────────────────────────────────────────────
class _StepCard extends StatelessWidget {
  final int stepCount;
  final Animation<double> pulseAnim;
  final bool isTracking;

  const _StepCard({
    required this.stepCount,
    required this.pulseAnim,
    required this.isTracking,
  });

  @override
  Widget build(BuildContext context) {
    final color = isTracking ? Colors.green : Colors.grey;
    return _Card(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ícone pulsante
          ScaleTransition(
            scale: pulseAnim,
            child: Icon(Icons.directions_walk, color: color, size: 22),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$stepCount',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: color,
                  height: 1.1,
                ),
              ),
              Text(
                'passos',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card de fundo compartilhado
// ─────────────────────────────────────────────────────────────────────────────
class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: child,
    );
  }
}
