import 'package:flutter/material.dart';
import 'package:wave/config.dart';
import 'package:wave/wave.dart';

/// The `CustomWaves` class creates a widget with custom wave configurations for a visually appealing
/// design.
class CustomWaves extends StatelessWidget {
  const CustomWaves({super.key});

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;

    return WaveWidget(
      config: CustomConfig(
        gradients: [
          [
            const Color.fromRGBO(173, 216, 230, 0.8), // Azul pastel
            const Color.fromRGBO(191, 228, 238, 0.8),
          ],
          [
            const Color.fromRGBO(255, 182, 193, 1), // Rosa pastel
            const Color.fromRGBO(255, 218, 233, 1),
          ],
          [
            const Color.fromRGBO(176, 224, 230, 0.6), // Celeste pastel
            const Color.fromRGBO(202, 235, 238, 0.6),
          ],
          [
            const Color.fromRGBO(255, 240, 245, 0.4), // Lavanda pastel
            const Color.fromRGBO(230, 230, 250, 0.4),
          ],
        ],
        durations: [30000, 21000, 18000, 50000],
        heightPercentages: isPortrait
            ? [0.30, 0.28, 0.30, 0.26] // Alturas para modo retrato
            : [0.20, 0.18, 0.20, 0.16], // Alturas reducidas para modo paisaje
        blur: const MaskFilter.blur(BlurStyle.solid, 10),
        gradientBegin: Alignment.bottomLeft,
        gradientEnd: Alignment.topRight,
      ),
      waveAmplitude: 35,
      size: const Size(double.infinity, double.infinity),
    );
  }
}
