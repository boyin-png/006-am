import 'package:timer/features/timer/domain/repositories/timer_repository.dart';

class TickerRepositoryImpl implements TimerRepository {
  const TickerRepositoryImpl();

  @override
  Stream<int> ticker({required int ticks}) {
    return Stream.periodic(
      const Duration(seconds: 1),
      (x) => ticks - x - 1,
    ).take(ticks);
  }
}
