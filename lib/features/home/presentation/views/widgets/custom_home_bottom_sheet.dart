import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/core/di/dependency_injection.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';
import 'package:weather_app/features/home/domain/repositories/home_repository.dart';
import 'package:weather_app/features/home/presentation/views/widgets/bottom_action_button.dart';
import 'package:weather_app/features/home/presentation/views/widgets/expected_day_weather_item.dart';
import 'package:weather_app/features/home/presentation/views/widgets/prayer_times_bottom_sheet.dart';
import 'package:weather_app/generated/assets.dart';

class CustomHomeBottomSheet extends StatelessWidget {
  final WeatherModel weatherModel;

  const CustomHomeBottomSheet({super.key, required this.weatherModel});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24.0),
        topRight: Radius.circular(24.0),
      ),
      child: BackdropFilter(
        blendMode: BlendMode.srcOver,
        filter: ImageFilter.blur(
          sigmaX: 15,
          sigmaY: 360,
          tileMode: TileMode.repeated,
        ),
        child: Container(
          height: MediaQuery.sizeOf(context).height * 0.38,
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            color: const Color(0xff1C1B33).withValues(alpha: 0.01),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 40.0,
                height: 4.0,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12.0,
                  horizontal: 24.0,
                ),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white70.withValues(alpha: 0.1),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: const Text(
                          "ًWeather",
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _showPrayerTimes(context);
                        },
                        child: const Text(
                          "Prayer times",
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              SizedBox(
                height: 130.0,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemBuilder: (_, index) {
                    final forecastDay =
                        weatherModel.forecast.forecastday[index];
                    final date = DateTime.parse(forecastDay.date);
                    final dayName = DateFormat('EEE').format(date);

                    return ExpectedDayWeatherItem(
                      day: dayName,
                      weatherIconPath: weatherModel.current.condition.imagePath,
                      temperature:
                          "${index == 0 ? weatherModel.current.tempC.round() : forecastDay.day.maxTempC.round()}",
                      isNow: index == 0,
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 12.0),
                  itemCount: weatherModel.forecast.forecastday.length,
                ),
              ),
              Spacer(),
              BottomActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPrayerTimes(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              SizedBox(height: 16),
              Text(
                'Fetching prayer times...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );

    final repository = getIt<HomeRepository>();
    final result = await repository.getPrayerTimes(
      weatherModel.location.lat,
      weatherModel.location.lon,
    );

    // Close loading dialog
    if (context.mounted) Navigator.of(context).pop();

    result.fold(
      (error) {
        // Show error
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to fetch prayer times: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      (prayerTimes) {
        // Show prayer times bottom sheet
        if (context.mounted) {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (context) =>
                PrayerTimesBottomSheet(prayerTimes: prayerTimes),
          );
        }
      },
    );
  }
}
