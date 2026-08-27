import 'package:signals/signals.dart';
import '../common/errors.dart';
import '../domain/get_weather_usecase.dart';
import '../domain/weather_entity.dart';

class WeatherNotifier {
  final GetWeatherUsecase usecase;
  final weatherEntity = signal<WeatherEntity?>(null);
  Failure? failure;

  WeatherNotifier({required this.usecase});

  Future<void> getCurrentWeather(String city) async {
    final result = await usecase(city: city);
    result.fold(
      (failure) {
        this.failure = failure;
        weatherEntity.value = null;
      },
      (entity) {
        weatherEntity.value = entity;
        failure = null;
      },
    );
  }
}
