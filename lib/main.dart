import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weather_app/core/di/dependency_injection.dart';
import 'package:weather_app/core/routing/routing_constances.dart';
import 'package:weather_app/core/routing/routing_manager.dart';
import 'package:weather_app/features/home/presentation/views/home_view.dart';
import 'package:weather_app/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  await setupDependencyInjection();

  // make the status bar transparent ans white
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutingConstants.homeRoute,
      onGenerateRoute: AppRoutingManager().onGenerateRoute,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
      ),),
      home: const HomeView(),
    );
  }
}
