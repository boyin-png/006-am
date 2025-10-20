import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/core/app/timer_app.dart';
import 'package:timer/features/timer/data/repositories/timer_repository_impl.dart';
import 'package:timer/features/timer/domain/entities/ticker.dart';
import 'package:timer/features/timer/domain/repositories/timer_repository.dart';

void main() {
  runApp(
    RepositoryProvider<TimerRepository>(
      create: (context) => TimerRepositoryImpl(const Ticker()),
      child: const TimerApp(),
    ),
  );
}