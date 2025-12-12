import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

abstract class SearchRemoteDataSource {
  Future<Map<String, dynamic>> searchWeather(String query);
}

class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  final Dio dio;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  static const String _baseUrl = 'https://api.weatherapi.com/v1';
  static const String _apiKey = 'bd2121f88915444492f144852251112';

  SearchRemoteDataSourceImpl({required this.dio});

  @override
  Future<Map<String, dynamic>> searchWeather(String query) async {
    logger.d('🔍 Searching weather data for: $query');

    try {
      final response = await dio.get(
        '$_baseUrl/forecast.json',
        queryParameters: {
          'key': _apiKey,
          'q': query,
          'days': 1,
          'aqi': 'yes',
          'alerts': 'no',
        },
      );

      if (response.statusCode == 200) {
        logger.i('✅ Weather data fetched successfully for: $query');
        logger.d(
          '📍 Location: ${response.data['location']['name']}, ${response.data['location']['country']}',
        );
        logger.d('🌡️ Temperature: ${response.data['current']['temp_c']}°C');
        logger.d(
          '☁️ Condition: ${response.data['current']['condition']['text']}',
        );
        return response.data;
      } else {
        logger.e(
          '❌ Failed to load weather data. Status code: ${response.statusCode}',
        );
        throw Exception('Failed to load weather data');
      }
    } on DioException catch (e) {
      logger.e('❌ Dio Exception occurred', error: e);
      logger.e('Error type: ${e.type}');
      logger.e('Error message: ${e.message}');
      throw Exception('Error fetching weather: ${e.message}');
    } catch (e) {
      logger.e('❌ Unexpected error occurred', error: e);
      throw Exception('Error fetching weather: $e');
    }
  }
}
