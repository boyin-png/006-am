import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';
import 'package:timer/features/timer/data/repositories/ticker_repository_impl.dart';
import 'package:timer/features/timer/presentation/screens/timer_screen.dart';

Future<void> main() async {
  // Asegurarnos de que las dependencias de Flutter estén inicializadas
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar el AudioPlayer
  final audioPlayer = AudioPlayer();
  // Do not pre-set the source here; we'll play the asset on demand from the bloc.

  runApp(MyApp(audioPlayer: audioPlayer));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.audioPlayer});

  final AudioPlayer audioPlayer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Timer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          foregroundColor: Colors.white,
        ),
      ),
      home: BlocProvider(
        create: (context) => TimerBloc(
          timerRepository: const TickerRepositoryImpl(),
          audioPlayer: audioPlayer,
        ),
        child: const TimerScreen(),
      ),
    );
  }
}
