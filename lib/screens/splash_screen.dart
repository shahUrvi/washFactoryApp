import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'home_screen.dart';
import 'admin_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  bool zoom = false;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  // ✅ CHECK SAVED LOGIN

  void checkLogin() async {

    await Future.delayed(const Duration(seconds: 2));

    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? phone = prefs.getString("phone");
    String? role = prefs.getString("role");

    if (phone == null) {

      // NOT LOGGED IN

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );

    } else {

      // LOGGED IN

      if (role == "admin") {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminHomeScreen(),
          ),
        );

      } else {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );

      }

    }

  }

  void toggleZoom() {
    setState(() {
      zoom = !zoom;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFFE0B2),

      body: Center(

        child: GestureDetector(

          onTap: toggleZoom,

          child: AnimatedScale(
            duration: const Duration(milliseconds: 200),
            scale: zoom ? 1.25 : 1,

            child: Image.asset(
              "assets/logo.png",
              width: MediaQuery.of(context).size.width * 0.75,
            ),
          ),
        ),
      ),
    );
  }
}