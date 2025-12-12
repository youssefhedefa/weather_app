import 'package:equatable/equatable.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';

enum SearchStatus { initial, loading, success, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final List<WeatherModel> searchResults;
  final String? errorMessage;
  final String query;

  const SearchState({
    this.status = SearchStatus.initial,
    this.searchResults = const [],
    this.errorMessage,
    this.query = '',
  });

  SearchState copyWith({
    SearchStatus? status,
    List<WeatherModel>? searchResults,
    String? errorMessage,
    String? query,
  }) {
    return SearchState(
      status: status ?? this.status,
      searchResults: searchResults ?? this.searchResults,
      errorMessage: errorMessage ?? this.errorMessage,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [status, searchResults, errorMessage, query];
}

