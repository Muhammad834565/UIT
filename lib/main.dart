import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/get_started_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/favorites_screen.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise Firebase (required for Firestore favorites).
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // App continues without Firebase — favorites will be silently disabled.
    debugPrint('⚠ Firebase init failed: $e');
  }

  runApp(const RecipeHub());
}

class RecipeHub extends StatelessWidget {
  const RecipeHub({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder rebuilds MaterialApp whenever theme toggles.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeNotifier,
      builder: (_, themeMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Recipe Hub',
          themeMode: themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          initialRoute: '/',
          routes: {
            '/':          (_) => const SplashScreen(),
            '/getstarted':(_) => const GetStartedScreen(),
            '/login':     (_) => const LoginScreen(),
            '/signup':    (_) => const SignUpScreen(),
            '/home':      (_) => const HomeScreen(),
            '/favorites': (_) => const FavoritesScreen(),
          },
        );
      },
    );
  }
}