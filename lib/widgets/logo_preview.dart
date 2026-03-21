import 'package:flutter/material.dart';

class LogoPreview {

  static void show(BuildContext context) {

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {

        return Dialog(
          backgroundColor: Colors.transparent,

          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),

                child: Image.asset(
                  "assets/logo.png",
                  width: 250,
                ),
              ),
            ),
          ),
        );

      },
    );

  }

}