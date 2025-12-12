import 'package:flutter/material.dart';
import 'package:weather_app/core/routing/custom_page_route.dart';
import 'package:weather_app/core/routing/routing_constances.dart';
import 'package:weather_app/features/chat_bot/presentation/views/chat_bot_view.dart';
import 'package:weather_app/features/home/presentation/views/home_view.dart';
import 'package:weather_app/features/search/presentation/view/search_view.dart';

class AppRoutingManager {
  AppRoutingManager._privateConstructor();

  static final AppRoutingManager _instance =
      AppRoutingManager._privateConstructor();

  factory AppRoutingManager() {
    return _instance;
  }

  Route? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutingConstants.homeRoute:
        return CustomPageRoute(child: const HomeView());
      case AppRoutingConstants.searchRoute:
        return CustomPageRoute(child: const SearchView());
        case AppRoutingConstants.chatBotRoute:
        return CustomPageRoute(child: const ChatBotView());
      default:
        return null;
    }
  }
}
