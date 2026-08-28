import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:signals/signals_flutter.dart';

import 'common/errors.dart';
import 'data/remote_datasource.dart';
import 'data/weather_repository_impl.dart';
import 'domain/get_weather_usecase.dart';
import 'domain/weather_entity.dart';
import 'presentation/weather_notifier.dart';
import 'presentation/weather_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late WeatherNotifier weatherNotifier;

  @override
  void initState() {
    super.initState();
    weatherNotifier = WeatherNotifier(
      usecase: GetWeatherUsecase(
        repository: WeatherRepositoryImpl(
          remoteDataSource: WeatherRemoteDataSource(client: http.Client()),
        ),
      ),
    );
  }

  @override
  void dispose() {
    weatherNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SignalProvider.multi(
            providers: [
              SignalProvider<Signal<WeatherEntity?>>.value(
                value: weatherNotifier.weather,
              ),
              SignalProvider<Signal<Failure?>>.value(
                value: weatherNotifier.failure,
              ),
              SignalProvider<Signal<WeatherNotifier>>.value(
                value: signal(weatherNotifier),
              ),
            ],
            child: const WeatherScreen(),
          ),
        ),
      ),
    );
  }
}
