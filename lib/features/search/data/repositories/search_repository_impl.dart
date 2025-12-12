import 'package:dartz/dartz.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';
import 'package:weather_app/features/search/data/datasources/search_remote_datasource.dart';
import 'package:weather_app/features/search/domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource searchRemoteDataSource;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  SearchRepositoryImpl({required this.searchRemoteDataSource});

  @override
  Future<Either<String, WeatherModel>> searchWeather(String query) async {
    logger.d('🔍 Repository: Searching weather for: $query');
    try {
      final json = await searchRemoteDataSource.searchWeather(query);
      final weatherModel = WeatherModel.fromJson(json);
      logger.i('✅ Repository: Weather data parsed successfully for: $query');
      return Right(weatherModel);
    } catch (e) {
      logger.e('❌ Repository: Failed to search weather', error: e);
      return Left(e.toString());
    }
  }
}

