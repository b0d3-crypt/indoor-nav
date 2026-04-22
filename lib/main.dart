import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/accelerometer_repository.dart';
import 'data/compass_repository.dart';
import 'domain/services/dead_reckoning_service.dart';
import 'domain/services/step_detector.dart';
import 'presentation/screens/map_screen.dart';
import 'state/position_notifier.dart';

void main() {
  runApp(const IndoorNavApp());
}

class IndoorNavApp extends StatelessWidget {
  const IndoorNavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AccelerometerRepository()),
        Provider(create: (_) => CompassRepository()),
        Provider(
            create: (_) => StepDetector(
                  threshold:
                      1.2, // m/s² acima da gravidade estimada; aumente se detectar passos fantasmas
                  cooldownMs:
                      250, // mínimo entre passos; aumente se contar passo duplo
                  alpha:
                      0.96, // filtro de gravidade; constante de tempo ~500ms com gameInterval
                )),
        Provider(
            create: (_) => DeadReckoningService(
                  stepLength: 0.75, // ajuste para sua passada em metros
                )),
        ChangeNotifierProvider(
          create: (ctx) => PositionNotifier(
            accelerometerRepository: ctx.read<AccelerometerRepository>(),
            compassRepository: ctx.read<CompassRepository>(),
            stepDetector: ctx.read<StepDetector>(),
            deadReckoningService: ctx.read<DeadReckoningService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'IndoorNav',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const MapScreen(),
      ),
    );
  }
}
