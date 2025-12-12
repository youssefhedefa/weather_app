import 'package:flutter/material.dart';
import 'package:weather_app/core/routing/routing_constances.dart';
import 'package:weather_app/core/theming/app_colors.dart';
import 'package:weather_app/generated/assets.dart';

class BottomActionButton extends StatefulWidget {
  const BottomActionButton({super.key});

  @override
  State<BottomActionButton> createState() => _BottomActionButtonState();
}

class _BottomActionButtonState extends State<BottomActionButton>
    with TickerProviderStateMixin {
  bool _showActionsButton = false;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _toggleActionsButton() async {
    if (_showActionsButton) {
      // closing → first animate then remove widgets
      await _controller.reverse();
      setState(() => _showActionsButton = false);
    } else {
      // opening → first add widgets then animate
      setState(() => _showActionsButton = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width * 0.6,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.imagesFloatingActionButtonBackgroundImg),
              fit: BoxFit.fill,
            ),
          ),
          child: IconButton(
            style: IconButton.styleFrom(
              splashFactory: NoSplash.splashFactory,
              foregroundColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            onPressed: _toggleActionsButton,
            icon: AnimatedRotation(
              duration: const Duration(milliseconds: 300),
              turns: _showActionsButton ? 0.5 : 0.0,
              child: AnimatedScale(
                scale: _showActionsButton ? 1.0 : 0.8,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: _showActionsButton ? 1 : 0.9,
                  child: Icon(
                    Icons.keyboard_arrow_up,
                    size: 48,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          ),
        ),

        if (_showActionsButton)
          Positioned(
            top: -28,
            left: MediaQuery.sizeOf(context).width * 0.48,
            child: _buildAnimatedButton(Icons.message_rounded, () {
              Navigator.pushNamed(context, AppRoutingConstants.chatBotRoute);
            }),
          ),
        if (_showActionsButton)
          Positioned(
            top: -28,
            right: MediaQuery.sizeOf(context).width * 0.48,
            child: _buildAnimatedButton(Icons.search, () {
              Navigator.pushNamed(context, AppRoutingConstants.searchRoute);
            }),
          ),
      ],
    );
  }

  Widget _buildAnimatedButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 90,
      height: 90,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              icon == Icons.search ? 8 : -5,
              40 * (1.3 - _controller.value),
            ),
            child: Transform.scale(
              scale: 0.6 + 0.6 * _controller.value,
              child: Opacity(opacity: _controller.value, child: child),
            ),
          );
        },
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(Assets.imagesButtonBackground, width: 90, height: 90),
              Icon(icon, size: 24, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
