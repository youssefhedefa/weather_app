import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/di/dependency_injection.dart';
import 'package:weather_app/features/home/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/home/presentation/cubit/weather_state.dart';
import 'package:weather_app/features/home/presentation/views/widgets/air_quality_bottom_sheet.dart';
import 'package:weather_app/features/home/presentation/views/widgets/custom_home_bottom_sheet.dart';
import 'package:weather_app/features/home/presentation/views/widgets/scaffold_with_background.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<WeatherCubit>()..fetchWeather(),
      child: const HomeViewBody(),
    );
  }
}

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        return ScaffoldWithBackground(
          hasHomeImage: state.status == WeatherStatus.success,
          bottomSheet: state.status == WeatherStatus.success
              ? CustomHomeBottomSheet(weatherModel: state.weatherModel!)
              : null,
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WeatherState state) {
    switch (state.status) {
      case WeatherStatus.loading:
        return _buildLoadingState();
      case WeatherStatus.error:
        return _buildErrorState(
          context,
          state.errorMessage ?? 'An error occurred',
        );
      case WeatherStatus.success:
        return _buildSuccessState(state);
      case WeatherStatus.initial:
        return _buildLoadingState();
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Beautiful animated loading indicator
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Getting your location...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Please wait',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Oops!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                context.read<WeatherCubit>().retryFetch();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.9),
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(WeatherState state) {
    final weather = state.weatherModel!;
    return Builder(
      builder: (context) {
        return Column(
          children: [
            const SizedBox(height: 28),
            Text(weather.location.name, style: const TextStyle(fontSize: 34)),
            Text(
              "${weather.current.tempC.round()}°",
              style: const TextStyle(fontSize: 78, fontWeight: FontWeight.w200),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  weather.current.condition.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    _showAirQualityBottomSheet(context, weather.current.airQuality);
                  },
                  icon: const Icon(Icons.info, size: 16, color: Colors.white70),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showAirQualityBottomSheet(BuildContext context, airQuality) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AirQualityBottomSheet(airQuality: airQuality),
    );
  }
}
