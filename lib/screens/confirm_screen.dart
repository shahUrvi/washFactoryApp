import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'history_screen.dart';

class ConfirmScreen extends StatelessWidget {

  final String message;

  const ConfirmScreen({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF4F5F7),

      appBar: AppBar(
        title:
        const Text("Request Sent"),
        backgroundColor:
        Colors.orange,
      ),

      body: Center(

        child: Padding(
          padding:
          const EdgeInsets.all(16),

          child: Container(

            padding:
            const EdgeInsets.all(20),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
              BorderRadius.circular(16),

              boxShadow: const [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black12,
                )
              ],

            ),

            child: Column(

              mainAxisSize:
              MainAxisSize.min,

              children: [

                /// ICON

                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 90,
                ),

                const SizedBox(height: 15),

                /// TITLE

                const Text(
                  "Request Sent Successfully",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                  textAlign:
                  TextAlign.center,
                ),

                const SizedBox(height: 10),

                /// MESSAGE

                if (message.isNotEmpty)

                  Text(
                    message,
                    textAlign:
                    TextAlign.center,
                    style:
                    const TextStyle(
                      color:
                      Colors.black54,
                    ),
                  ),

                const SizedBox(height: 20),

                /// BUTTON HOME

                SizedBox(
                  width:
                  double.infinity,
                  child:
                  ElevatedButton(

                    style:
                    ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      Colors.orange,
                    ),

                    onPressed: () {

                      Navigator.pushAndRemoveUntil(

                        context,

                        MaterialPageRoute(
                          builder: (_) =>
                          const HomeScreen(),
                        ),

                            (route) => false,
                      );
                    },

                    child:
                    const Text(
                        "Go Home"),
                  ),
                ),

                const SizedBox(height: 10),

                /// BUTTON HISTORY

                SizedBox(
                  width:
                  double.infinity,
                  child:
                  OutlinedButton(

                    onPressed: () {

                      Navigator.pushAndRemoveUntil(

                        context,

                        MaterialPageRoute(
                          builder: (_) =>
                          const HistoryScreen(),
                        ),

                            (route) => false,
                      );
                    },

                    child:
                    const Text(
                        "View History"),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}