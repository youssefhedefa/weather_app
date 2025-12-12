import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/home/data/datasources/location_datasource.dart';
import 'package:weather_app/features/home/data/datasources/prayer_times_remote_datasource.dart';
import 'package:weather_app/features/home/data/datasources/weather_remote_datasource.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';
import 'package:weather_app/features/home/data/models/prayer_times_model.dart';
import 'package:weather_app/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final LocationDataSource locationDataSource;
  final WeatherRemoteDataSource weatherRemoteDataSource;
  final PrayerTimesRemoteDataSource prayerTimesRemoteDataSource;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  HomeRepositoryImpl({
    required this.locationDataSource,
    required this.weatherRemoteDataSource,
    required this.prayerTimesRemoteDataSource,
  });

  @override
  Future<Either<String, Position>> getCurrentLocation() async {
    logger.d('📍 Repository: Getting current location...');
    try {
      final position = await locationDataSource.getCurrentLocation();
      logger.i('✅ Repository: Location obtained successfully');
      return Right(position);
    } catch (e) {
      logger.e('❌ Repository: Failed to get location', error: e);
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, WeatherModel>> getWeatherData(
      double lat, double lon) async {
    logger.d('🌤️ Repository: Getting weather data for lat=$lat, lon=$lon');
    try {
      final json = await weatherRemoteDataSource.getCurrentWeather(lat, lon);
      final weatherModel = WeatherModel.fromJson(json);
      logger.i('✅ Repository: Weather data parsed successfully');
      return Right(weatherModel);
    } catch (e) {
      logger.e('❌ Repository: Failed to get weather data', error: e);
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, PrayerTimesModel>> getPrayerTimes(
      double lat, double lon) async {
    logger.d('🕌 Repository: Getting prayer times for lat=$lat, lon=$lon');
    try {
      final json = await prayerTimesRemoteDataSource.getPrayerTimes(lat, lon);
      final prayerTimesModel = PrayerTimesModel.fromJson(json);
      logger.i('✅ Repository: Prayer times data parsed successfully');
      return Right(prayerTimesModel);
    } catch (e) {
      logger.e('❌ Repository: Failed to get prayer times', error: e);
      return Left(e.toString());
    }
  }
}

