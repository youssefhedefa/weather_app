import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:weather_app/core/network/api_logger_interceptor.dart';
import 'package:weather_app/features/home/data/datasources/location_datasource.dart';
import 'package:weather_app/features/home/data/datasources/prayer_times_remote_datasource.dart';
import 'package:weather_app/features/home/data/datasources/weather_remote_datasource.dart';
import 'package:weather_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:weather_app/features/home/domain/repositories/home_repository.dart';
import 'package:weather_app/features/home/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/search/data/datasources/search_remote_datasource.dart';
import 'package:weather_app/features/search/data/repositories/search_repository_impl.dart';
import 'package:weather_app/features/search/domain/repositories/search_repository.dart';
import 'package:weather_app/features/search/presentation/cubit/search_cubit.dart';
import 'package:weather_app/features/chat_bot/data/datasources/chat_remote_datasource.dart';
import 'package:weather_app/features/chat_bot/data/repositories/chat_repository_impl.dart';
import 'package:weather_app/features/chat_bot/domain/repositories/chat_repository.dart';
import 'package:weather_app/features/chat_bot/presentation/cubit/chat_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External dependencies - Dio with logging
  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add logger interceptor
    dio.interceptors.add(ApiLoggerInterceptor());

    return dio;
  });

  // Data sources
  getIt.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(),
  );

  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(dio: getIt()),
  );

  getIt.registerLazySingleton<PrayerTimesRemoteDataSource>(
    () => PrayerTimesRemoteDataSourceImpl(dio: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(
      locationDataSource: getIt(),
      weatherRemoteDataSource: getIt(),
      prayerTimesRemoteDataSource: getIt(),
    ),
  );


  // Search feature
  // Data sources
  getIt.registerLazySingleton<SearchRemoteDataSource>(
    () => SearchRemoteDataSourceImpl(dio: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<SearchRepository>(
    () => SearchRepositoryImpl(searchRemoteDataSource: getIt()),
  );

  // Cubit
  getIt.registerFactory<SearchCubit>(
    () => SearchCubit(searchRepository: getIt()),
  );

  // Chat bot feature
  // Data sources
  getIt.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(),
  );

  // Repository
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(chatRemoteDataSource: getIt()),
  );

  // Cubit
  getIt.registerFactory<ChatCubit>(
    () => ChatCubit(chatRepository: getIt()),
  );
  // Cubit
  getIt.registerFactory<WeatherCubit>(
    () => WeatherCubit(homeRepository: getIt()),
  );
}

