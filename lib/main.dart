import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
Future<void> _firebaseBgHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background message received");
}
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(
    _firebaseBgHandler,
  );
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  // allow portrait + landscape
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    const primaryColor = Color(0xFFF97316); // orange
    const darkBrown = Color(0xFF7C2D12); // brown header
    const softOrange = Color(0xFFFFB347); // light orange
    const brown = Color(0xFF8B4513); // accent brown
    const bgColor = Color(0xFFF9FAFB);
    const textDark = Color(0xFF1F2937);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(

        useMaterial3: true,

        primaryColor: primaryColor,

        scaffoldBackgroundColor: bgColor,

        fontFamily: 'Roboto',

        // ✅ APPBAR
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBrown,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),

        // ✅ CARD
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        // ✅ BUTTON
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 20,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
          ),
        ),

        // ✅ TEXTFIELD
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
        ),

        // ✅ TEXT
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: textDark),
          bodyLarge: TextStyle(color: textDark),
        ),

        // ✅ COLOR SCHEME (Material3 important)
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: softOrange,
          tertiary: brown,
          background: bgColor,
        ),

      ),

      home: const SplashScreen(),
    );
  }
}