import 'package:equatable/equatable.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherState extends Equatable {
  final WeatherStatus status;
  final WeatherModel? weatherModel;
  final String? errorMessage;
  final double? latitude;
  final double? longitude;

  const WeatherState({
    this.status = WeatherStatus.initial,
    this.weatherModel,
    this.errorMessage,
    this.latitude,
    this.longitude,
  });

  WeatherState copyWith({
    WeatherStatus? status,
    WeatherModel? weatherModel,
    String? errorMessage,
    double? latitude,
    double? longitude,
  }) {
    return WeatherState(
      status: status ?? this.status,
      weatherModel: weatherModel ?? this.weatherModel,
      errorMessage: errorMessage ?? this.errorMessage,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  List<Object?> get props => [status, weatherModel, errorMessage, latitude, longitude];
}

