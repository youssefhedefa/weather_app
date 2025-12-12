import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';
import 'package:weather_app/features/search/domain/repositories/search_repository.dart';
import 'package:weather_app/features/search/presentation/cubit/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchRepository searchRepository;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  Timer? _debounceTimer;
  static const Duration _debounceDuration = Duration(milliseconds: 500);

  SearchCubit({required this.searchRepository}) : super(const SearchState());

  void onSearchChanged(String query) {
    // Cancel previous timer if it exists
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      logger.d('🔍 Cubit: Query is empty, clearing results');
      emit(state.copyWith(
        status: SearchStatus.initial,
        searchResults: [],
        query: query,
      ));
      return;
    }

    // Update query immediately to show user input
    emit(state.copyWith(query: query));

    // Set up new debounce timer
    _debounceTimer = Timer(_debounceDuration, () {
      logger.d('🔍 Cubit: Debounce timer triggered, searching for: $query');
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    logger.d('🔄 Cubit: Starting search for: $query');
    emit(state.copyWith(status: SearchStatus.loading));
    logger.d('📊 Cubit: State changed to LOADING');

    final result = await searchRepository.searchWeather(query.trim());

    result.fold(
      (error) {
        logger.e('❌ Cubit: Search error - $error');
        emit(state.copyWith(
          status: SearchStatus.error,
          errorMessage: error,
        ));
        logger.d('📊 Cubit: State changed to ERROR');
      },
      (weatherModel) {
        logger.i('✅ Cubit: Weather data received successfully');
        logger.d('📍 Location: ${weatherModel.location.name}');
        logger.d('🌡️ Temperature: ${weatherModel.current.tempC}°C');
        logger.d('☁️ Condition: ${weatherModel.current.condition.text}');

        // Add to results list (keeping existing results and adding new one)
        final updatedResults = List<WeatherModel>.from(state.searchResults);

        // Check if location already exists in results, if so update it
        final existingIndex = updatedResults.indexWhere(
          (model) => model.location.name.toLowerCase() == weatherModel.location.name.toLowerCase(),
        );

        if (existingIndex != -1) {
          updatedResults[existingIndex] = weatherModel;
        } else {
          updatedResults.insert(0, weatherModel); // Add to beginning
        }

        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: updatedResults,
        ));
        logger.d('📊 Cubit: State changed to SUCCESS');
      },
    );
  }

  void clearSearch() {
    logger.d('🧹 Cubit: Clearing search');
    _debounceTimer?.cancel();
    emit(const SearchState());
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}

