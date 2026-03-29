import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'providers/user_provider.dart';
import 'providers/task_provider.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  // Initialize notification service (FCM + local notifications)
  await NotificationService().init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: const NexusTaskApp(),
    ),
  );
}

class NexusTaskApp extends StatelessWidget {
  const NexusTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NexusTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF135BEC),
          primary: const Color(0xFF135BEC),
          surface: const Color(0xFFF9F9F9),
          onSurface: const Color(0xFF000000),
          surfaceContainerLowest: const Color(0xFFFFFFFF),
          surfaceContainerLow: const Color(0xFFF3F3F3),
          surfaceContainer: const Color(0xFFEEEEEE),
          surfaceContainerHigh: const Color(0xFFE8E8E8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ).copyWith(
          displayLarge: GoogleFonts.manrope(
              color: const Color(0xFF000000), letterSpacing: -0.02),
          displayMedium: GoogleFonts.manrope(
              color: const Color(0xFF000000), letterSpacing: -0.02),
          displaySmall: GoogleFonts.manrope(
              color: const Color(0xFF000000), letterSpacing: -0.02),
          headlineLarge:
              GoogleFonts.manrope(color: const Color(0xFF000000)),
          headlineMedium:
              GoogleFonts.manrope(color: const Color(0xFF000000)),
          headlineSmall:
              GoogleFonts.manrope(color: const Color(0xFF000000)),
          titleLarge: GoogleFonts.manrope(color: const Color(0xFF000000)),
          titleMedium: GoogleFonts.inter(color: const Color(0xFF000000)),
          titleSmall: GoogleFonts.inter(color: const Color(0xFF000000)),
          bodyLarge: GoogleFonts.inter(color: const Color(0xFF000000)),
          bodyMedium: GoogleFonts.inter(color: const Color(0xFF000000)),
          bodySmall: GoogleFonts.inter(color: const Color(0xFF000000)),
          labelLarge: GoogleFonts.inter(color: const Color(0xFF000000)),
          labelMedium: GoogleFonts.inter(color: const Color(0xFF000000)),
          labelSmall: GoogleFonts.inter(color: const Color(0xFF000000)),
        ).apply(
          bodyColor: const Color(0xFF000000),
          displayColor: const Color(0xFF000000),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
