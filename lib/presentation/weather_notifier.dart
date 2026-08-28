import 'package:flutter/foundation.dart';
import 'package:signals/signals.dart';
import '../common/errors.dart';
import '../domain/get_weather_usecase.dart';
import '../domain/weather_entity.dart';

class WeatherNotifier {
  final GetWeatherUsecase usecase;
  final weather = signal<WeatherEntity?>(null);
  final failure = signal<Failure?>(null);

  WeatherNotifier({required this.usecase});

  Future<void> getCurrentWeather(String city) async {
    debugPrint(city);
    final result = await usecase(city: city);
    result.fold(
      (failure) {
        batch(() {
          this.failure.value = failure;
          weather.value = null;
        });
      },
      (entity) {
        batch(() {
          weather.value = entity;
          failure.value = null;
        });
      },
    );
  }

  void dispose() {
    weather.dispose();
    failure.dispose();
  }
}
