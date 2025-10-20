import 'package:flutter/material.dart';
import 'package:timer/core/theme/app_theme.dart';
import 'package:timer/features/timer/presentation/screens/timer_screen.dart';

class TimerApp extends StatelessWidget {
  const TimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme().getTheme(),
      home: const TimerScreen(),
    );
  }
}
