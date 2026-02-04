import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Scale from 0.5 → 1.0
    _animation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // Start animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use try-catch to handle theme access issues
    Color backgroundColor;
    Color iconColor;
    try {
      final cs = Theme.of(context).colorScheme;
      backgroundColor = cs.background;
      iconColor = cs.primary;
    } catch (e) {
      // Fallback colors if theme is not available
      backgroundColor = const Color(0xFFFFFFFF);
      iconColor = const Color(0xFF023471);
    }

    try {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: ScaleTransition(
            scale: _animation,
            child: Image.asset(
              "assets/klogo.png",
              width: 150,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image fails to load
                return Icon(
                  Icons.school,
                  size: 150,
                  color: iconColor,
                );
              },
            ),
          ),
        ),
      );
    } catch (e) {
      // Ultimate fallback - simple widget that always works
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Icon(
            Icons.school,
            size: 150,
            color: iconColor,
          ),
        ),
      );
    }
  }
}
