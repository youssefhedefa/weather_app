import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

abstract class PrayerTimesRemoteDataSource {
  Future<Map<String, dynamic>> getPrayerTimes(double latitude, double longitude);
}

class PrayerTimesRemoteDataSourceImpl implements PrayerTimesRemoteDataSource {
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

  static const String _baseUrl = 'https://api.aladhan.com/v1';

  PrayerTimesRemoteDataSourceImpl({required this.dio});

  @override
  Future<Map<String, dynamic>> getPrayerTimes(double latitude, double longitude) async {
    logger.d('🕌 Fetching prayer times for coordinates: lat=$latitude, lon=$longitude');

    try {
      final response = await dio.get(
        '$_baseUrl/timings',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
        },
      );

      if (response.statusCode == 200) {
        logger.i('✅ Prayer times fetched successfully');
        logger.d('🕌 Prayer times retrieved for location');
        return response.data;
      } else {
        logger.e('❌ Failed to load prayer times. Status code: ${response.statusCode}');
        throw Exception('Failed to load prayer times');
      }
    } on DioException catch (e) {
      logger.e('❌ Dio Exception occurred', error: e);
      logger.e('Error type: ${e.type}');
      logger.e('Error message: ${e.message}');
      throw Exception('Error fetching prayer times: ${e.message}');
    } catch (e) {
      logger.e('❌ Unexpected error occurred', error: e);
      throw Exception('Error fetching prayer times: $e');
    }
  }
}

