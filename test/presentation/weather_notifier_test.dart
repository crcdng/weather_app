import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:signals/signals.dart';
import 'package:weather_app/common/errors.dart';
import 'package:weather_app/domain/get_weather_usecase.dart';
import 'package:weather_app/domain/weather_entity.dart';
import 'package:weather_app/presentation/weather_notifier.dart';

class MockGetWeatherUseCase extends Mock implements GetWeatherUsecase {}

void main() {
  late MockGetWeatherUseCase mockGetWeatherUseCase;
  late WeatherNotifier sut;

  const testCityName = "Berlin";
  const testNonCityName = "Beeeeerlin";

  const testWeatherEntity = WeatherEntity(
    city: "Berlin",
    main: "Clear",
    description: "clear sky",
    temperature: 22.91,
    pressure: 987,
    humidity: 60,
  );

  setUp(() {
    mockGetWeatherUseCase = MockGetWeatherUseCase();
    sut = WeatherNotifier(usecase: mockGetWeatherUseCase);
  });

  test('should not set fields at the beginning', () async {
    expect(sut.weather.value, null);
    expect(sut.failure.value, null);
  });

  group('get current weather', () {
    test('should call the use case', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testCityName),
      ).thenAnswer((_) async => const Right(testWeatherEntity));

      await sut.getCurrentWeather(testCityName);

      verify(() => mockGetWeatherUseCase.call(city: testCityName)).called(1);
    });

    test('weather should have an effect when retrieved', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testCityName),
      ).thenAnswer((_) async => const Right(testWeatherEntity));

      await sut.getCurrentWeather(testCityName);

      var hasEffect = false;
      effect(() {
        final _ = sut.weather.value;
        hasEffect = true;
      });
      expect(hasEffect, equals(true));
    });

    test('failure should have an effect', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testNonCityName),
      ).thenAnswer((_) async => const Left(CityNotFoundFailure()));

      await sut.getCurrentWeather(testNonCityName);

      var hasEffect = false;
      effect(() {
        final _ = sut.failure.value;
        hasEffect = true;
      });
      expect(hasEffect, equals(true));
    });

    test(
      'should set the WeatherEntity field only on successful call',
      () async {
        when(
          () => mockGetWeatherUseCase.call(city: testCityName),
        ).thenAnswer((_) async => const Right(testWeatherEntity));

        await sut.getCurrentWeather(testCityName);

        expect(sut.weather.value, equals(testWeatherEntity));
        expect(sut.failure.value, equals(null));
      },
    );

    test('should set the Failure field only on CityNotFoundFailure', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testNonCityName),
      ).thenAnswer((_) async => const Left(CityNotFoundFailure()));

      await sut.getCurrentWeather(testNonCityName);

      expect(sut.weather.value, equals(null));
      expect(sut.failure.value, equals(const CityNotFoundFailure()));
    });

    test('should set the Failure field only on ApiKeyFailure', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testNonCityName),
      ).thenAnswer((_) async => const Left(ApiKeyFailure()));

      await sut.getCurrentWeather(testNonCityName);

      expect(sut.weather.value, equals(null));
      expect(sut.failure.value, equals(const ApiKeyFailure()));
    });

    test('should set the Failure field only on ServerFailure', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testNonCityName),
      ).thenAnswer((_) async => const Left(ServerFailure()));

      await sut.getCurrentWeather(testNonCityName);

      expect(sut.weather.value, equals(null));
      expect(sut.failure.value, equals(const ServerFailure()));
    });

    test('should set the Failure field only on ConnectionFailure', () async {
      when(
        () => mockGetWeatherUseCase.call(city: testNonCityName),
      ).thenAnswer((_) async => const Left(ConnectionFailure()));

      await sut.getCurrentWeather(testNonCityName);

      expect(sut.weather.value, equals(null));
      expect(sut.failure.value, equals(const ConnectionFailure()));
    });
  });
}
