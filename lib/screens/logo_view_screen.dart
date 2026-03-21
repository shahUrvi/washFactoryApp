import 'package:flutter/material.dart';

class LogoViewScreen extends StatelessWidget {
  const LogoViewScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Center(

        child: Hero(
          tag: "logo",
          child: Image.asset(
            "assets/logo.png",
          ),
        ),

      ),
    );
  }
}