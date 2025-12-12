import 'package:flutter/material.dart';

class ExpectedDayWeatherItem extends StatelessWidget {
  const ExpectedDayWeatherItem({
    super.key,
    required this.day,
    required this.weatherIconPath,
    required this.temperature,
    this.isNow = false,
  });

  final String day;
  final String weatherIconPath;
  final String temperature;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 14.0),
      decoration: BoxDecoration(
        color: isNow ? Color(0xff48329E) : Color(0xff413273),
        borderRadius: BorderRadius.circular(32.0),
        border: isNow
            ? Border.all(color: Color(0xff855CDC), width: 1.0)
            : Border.all(color: Color(0xff7F5BA9), width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: isNow ? 1.0 : 0.7),
            ),
          ),
          const SizedBox(height: 8.0),
          Image.asset(
            weatherIconPath,
            width: 32.0,
            height: 32.0,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 8.0),
          Text(
            "$temperature°",
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: isNow ? 1.0 : 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
