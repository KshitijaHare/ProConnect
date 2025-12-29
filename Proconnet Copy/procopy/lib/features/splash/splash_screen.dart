import 'package:flutter/material.dart';
import 'package:procopy/voice_manager.dart';

import 'supplay_chain.dart'; // 👈 voice manager

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // 🎤 Voice greeting
    VoiceManager().speak("Welcome to the proconnect app");

    // 🌀 Initialize animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // ✨ Define fade and scale animations
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    // 💥 Scale from smaller to larger (slightly more noticeable)
    _scaleAnimation = Tween<double>(
      begin: 0.6,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // ▶ Start animation
    _controller.forward();

    // ⏳ Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ProLoginPage()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation, // 👈 fade in
          child: ScaleTransition(
            scale: _scaleAnimation, // 👈 zoom in
            child: Image.asset(
              "assets/pro.jpg",
              height: 350, // ⬆ increased height
              width: 350, // ⬆ increased width
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
