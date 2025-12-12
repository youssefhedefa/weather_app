import 'package:flutter/material.dart';
import 'package:weather_app/generated/assets.dart';

class ScaffoldWithBackground extends StatelessWidget {
  const ScaffoldWithBackground({
    super.key,
    required this.body,
    this.floatingActionButton,
    this.bottomSheet,
    this.hasHomeImage = false,
  });

  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomSheet;
  final bool hasHomeImage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: false,
      bottomSheet: bottomSheet,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            Assets.imagesAppBackground,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          if (hasHomeImage)
            Padding(
              padding: const EdgeInsets.only(top: 52.0),
              child: Image.asset(
                Assets.imagesHomeImg,
                width: MediaQuery.sizeOf(context).width * 0.8,
                height: MediaQuery.sizeOf(context).height * 0.5,
                fit: BoxFit.contain,
              ),
            ),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
