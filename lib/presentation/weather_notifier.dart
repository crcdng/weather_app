import 'package:flutter/foundation.dart';
import 'package:signals/signals.dart';
import '../common/errors.dart';
import '../domain/get_weather_usecase.dart';
import '../domain/weather_entity.dart';

class WeatherNotifier {
  final GetWeatherUsecase usecase;
  final weatherEntity = signal<WeatherEntity?>(null);
  final failure = signal<Failure?>(null);

  WeatherNotifier({required this.usecase});

  Future<void> getCurrentWeather(String city) async {
    debugPrint(city);
    final result = await usecase(city: city);
    result.fold(
      (failure) {
        debugPrint("failure");
        this.failure.value = failure;
        weatherEntity.value = null;
      },
      (entity) {
        debugPrint("success");
        weatherEntity.value = entity;
        failure.value = null;
      },
    );
  }
}
