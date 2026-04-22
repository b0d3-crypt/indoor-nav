import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/position_notifier.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<PositionNotifier>();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Linha de status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(
                  label: 'Passos',
                  value: '${notifier.stepCount}',
                  icon: Icons.directions_walk),
              _Chip(
                label: 'X',
                value: '${notifier.currentPosition.x.toStringAsFixed(2)}m',
                icon: Icons.east,
              ),
              _Chip(
                label: 'Y',
                value: '${notifier.currentPosition.y.toStringAsFixed(2)}m',
                icon: Icons.north,
              ),
              _Chip(
                label: 'Direção',
                value: '${notifier.currentHeading.toStringAsFixed(0)}°',
                icon: Icons.explore,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Botões
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      notifier.isTracking ? null : notifier.startTracking,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: notifier.isTracking ? notifier.stopTracking : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Parar'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.orange),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: notifier.reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Resetar'),
                ),
              ),
            ],
          ),

          if (!notifier.isTracking && notifier.stepCount == 0)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Pressione Iniciar para definir o ponto de origem',
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _Chip({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}
