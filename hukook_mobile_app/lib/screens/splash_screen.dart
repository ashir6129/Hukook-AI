import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:hukook_mobile_app/screens/home_screen.dart';
import 'package:hukook_mobile_app/theme/app_theme.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class SplashScreen extends StatefulWidget {
  final bool isResume;
  const SplashScreen({super.key, this.isResume = false});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    // Shorter delay if just resuming, full delay on cold start
    final delay = widget.isResume ? 1200 : 2500;
    await Future.delayed(Duration(milliseconds: delay));
    
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Elegant Background Glow
          Center(
            child: FadeIn(
              duration: const Duration(seconds: 1),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      HukookTheme.emeraldGreen.withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ZoomIn(
                  duration: const Duration(milliseconds: 1000),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: HukookTheme.justiceGold.withOpacity(0.3), width: 2),
                    ),
                    child: Image.asset(
                      'assets/app_logo.png',
                      height: 120,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: Text(
                    'HUKOOK AI',
                    style: TextStyle(
                      color: HukookTheme.justiceGold,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: Text(
                    'Justice in the Digital Age',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                const SpinKitFadingCube(
                  color: HukookTheme.emeraldGreen,
                  size: 30,
                ),
              ],
            ),
          ),
          
          // Bottom National Pride Tag
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: FadeIn(
              delay: const Duration(milliseconds: 1000),
              child: const Text(
                'By Pakistani Citizens, For Pakistani Citizens 🇵🇰',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
