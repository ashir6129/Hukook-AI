import 'package:flutter/material.dart';
import 'package:hukook_mobile_app/screens/splash_screen.dart';
import 'package:hukook_mobile_app/theme/app_theme.dart';

void main() {
  runApp(const HukookApp());
}

class HukookApp extends StatefulWidget {
  const HukookApp({super.key});

  @override
  State<HukookApp> createState() => _HukookAppState();
}

class _HukookAppState extends State<HukookApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Navigate to splash screen on every resume
      _navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SplashScreen(isResume: true)),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Hukook AI',
      debugShowCheckedModeBanner: false,
      theme: HukookTheme.lightTheme,
      darkTheme: HukookTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
