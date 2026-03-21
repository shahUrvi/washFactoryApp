import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';
import 'profile_setup_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final name = TextEditingController();
  final phone = TextEditingController();
  final keyPass = TextEditingController();
  final email = TextEditingController();

  void register() async {

    Session.clear();

    if (name.text.isEmpty ||
        phone.text.isEmpty ||
        keyPass.text.isEmpty) {
      return;
    }

    var check = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: phone.text.trim())
        .get();

    if (check.docs.isNotEmpty) {
      return;
    }

    await FirebaseFirestore.instance
        .collection("users")
        .add({

      "name": name.text.trim(),
      "phone": phone.text.trim(),
      "key": keyPass.text.trim(),
      "email": email.text.trim(),

      "role": "user",
      "profileDone": false,

      "createdAt": Timestamp.now(),

    });

    Session.name = name.text.trim();
    Session.phone = phone.text.trim();
    Session.role = "user";
    Session.profileDone = false;
    Session.isLoggedIn = true;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileSetupScreen(),
      ),
    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [

                    /// 🔥 LOGO + TITLE
                    Image.asset(
                      "assets/logo.png",
                      height: 80,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Wash Factory",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Create your account",
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// 🔥 FORM CARD
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),

                      child: Column(
                        children: [

                          /// NAME
                          TextField(
                            controller: name,
                            decoration: InputDecoration(
                              labelText: "Full Name",
                              prefixIcon: const Icon(Icons.person, color: Colors.orange),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// PHONE
                          TextField(
                            controller: phone,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: "Phone Number",
                              prefixIcon: const Icon(Icons.phone, color: Colors.orange),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// KEY
                          TextField(
                            controller: keyPass,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: "Secret Key",
                              prefixIcon: const Icon(Icons.lock, color: Colors.orange),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// EMAIL
                          TextField(
                            controller: email,
                            decoration: InputDecoration(
                              labelText: "Email (optional)",
                              prefixIcon: const Icon(Icons.email, color: Colors.orange),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          /// 🔥 REGISTER BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              onPressed: register,
                              child: const Text(
                                "Register",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          /// LOGIN LINK
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Already have an account? Login",
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}