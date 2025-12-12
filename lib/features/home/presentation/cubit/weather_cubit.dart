import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/home/domain/repositories/home_repository.dart';
import 'package:weather_app/features/home/presentation/cubit/weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final HomeRepository homeRepository;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  WeatherCubit({required this.homeRepository}) : super(const WeatherState());

  Future<void> fetchWeather() async {
    logger.d('🔄 Cubit: Starting weather fetch...');
    emit(state.copyWith(status: WeatherStatus.loading));
    logger.d('📊 Cubit: State changed to LOADING');

    // First, get the current location
    final locationResult = await homeRepository.getCurrentLocation();

    locationResult.fold(
      (error) {
        logger.e('❌ Cubit: Location error - $error');
        emit(state.copyWith(
          status: WeatherStatus.error,
          errorMessage: error,
        ));
        logger.d('📊 Cubit: State changed to ERROR');
      },
      (position) async {
        logger.i('✅ Cubit: Location obtained - lat=${position.latitude}, lon=${position.longitude}');

        // Location obtained successfully, now fetch weather
        emit(state.copyWith(
          latitude: position.latitude,
          longitude: position.longitude,
        ));

        final weatherResult = await homeRepository.getWeatherData(
          position.latitude,
          position.longitude,
        );

        weatherResult.fold(
          (error) {
            logger.e('❌ Cubit: Weather fetch error - $error');
            emit(state.copyWith(
              status: WeatherStatus.error,
              errorMessage: error,
            ));
            logger.d('📊 Cubit: State changed to ERROR');
          },
          (weatherModel) {
            logger.i('✅ Cubit: Weather data received successfully');
            logger.d('📍 Location: ${weatherModel.location.name}');
            logger.d('🌡️ Temperature: ${weatherModel.current.tempC}°C');
            logger.d('☁️ Condition: ${weatherModel.current.condition.text}');
            emit(state.copyWith(
              status: WeatherStatus.success,
              weatherModel: weatherModel,
            ));
            logger.d('📊 Cubit: State changed to SUCCESS');
          },
        );
      },
    );
  }

  void retryFetch() {
    logger.d('🔄 Cubit: User requested retry');
    fetchWeather();
  }
}

