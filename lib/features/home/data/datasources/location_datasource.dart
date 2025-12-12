import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

abstract class LocationDataSource {
  Future<Position> getCurrentLocation();
  Future<bool> checkPermission();
  Future<bool> requestPermission();
}

class LocationDataSourceImpl implements LocationDataSource {
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  @override
  Future<Position> getCurrentLocation() async {
    logger.d('📍 Attempting to get current location...');

    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      logger.e('❌ Location services are disabled');
      throw Exception('Location services are disabled. Please enable location services.');
    }
    logger.i('✅ Location services are enabled');

    // Check permission
    permission = await Geolocator.checkPermission();
    logger.d('🔐 Current permission status: $permission');

    if (permission == LocationPermission.denied) {
      logger.d('⚠️ Permission denied, requesting permission...');
      permission = await Geolocator.requestPermission();
      logger.d('🔐 Permission after request: $permission');

      if (permission == LocationPermission.denied) {
        logger.e('❌ Location permissions are denied');
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      logger.e('❌ Location permissions are permanently denied');
      throw Exception('Location permissions are permanently denied, we cannot request permissions.');
    }

    logger.i('✅ Location permission granted, fetching position...');

    // Get current position
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    logger.i('✅ Location obtained successfully');
    logger.d('📍 Latitude: ${position.latitude}');
    logger.d('📍 Longitude: ${position.longitude}');
    logger.d('🎯 Accuracy: ${position.accuracy}m');

    return position;
  }

  @override
  Future<bool> checkPermission() async {
    logger.d('🔐 Checking location permission...');
    final permission = await Geolocator.checkPermission();
    final hasPermission = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    logger.d('🔐 Has permission: $hasPermission (status: $permission)');
    return hasPermission;
  }

  @override
  Future<bool> requestPermission() async {
    logger.d('🔐 Requesting location permission...');
    final permission = await Geolocator.requestPermission();
    final hasPermission = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    logger.d('🔐 Permission granted: $hasPermission (status: $permission)');
    return hasPermission;
  }
}

