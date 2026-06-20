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
  String securityQuestion = "";
  final securityAnswer = TextEditingController();
  bool loading = false;

  Future<void> register() async {

    if (loading) return;

    FocusScope.of(context).unfocus();

    String n = name.text.trim();
    String p = phone.text.trim();
    String k = keyPass.text.trim();
    String e = email.text.trim();
    if (n.isEmpty || p.isEmpty || k.isEmpty ||
        securityQuestion.isEmpty || securityAnswer.text.trim().isEmpty)
     {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all required fields")),
      );

      return;
    }

    if (p.length < 8) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid phone number")),
      );

      return;
    }

    if (k.length < 4) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Key must be 4+ chars")),
      );

      return;
    }

    setState(() => loading = true);

    try {

      var check = await FirebaseFirestore.instance
          .collection("users")
          .where("phone", isEqualTo: p)
          .get();

      if (!mounted) return;

      if (check.docs.isNotEmpty) {

        setState(() => loading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Phone already registered")),
        );

        return;
      }

      await FirebaseFirestore.instance
          .collection("users")
          .add({

        "name": n,
        "phone": p,
        "key": k,
        "email": e,

        "role": "user",
        "profileDone": false,

        "address": "",
        "city": "",
        "vehicles": [],
        "bookings": [],

        "isBlocked": false,

        "createdAt": Timestamp.now(),
        "securityQuestion": securityQuestion,
        "securityAnswer": securityAnswer.text.trim().toLowerCase(),

      });

      if (!mounted) return;

      Session.clear();

      Session.name = n;
      Session.phone = p;
      Session.role = "user";
      Session.profileDone = false;
      Session.isLoggedIn = true;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfileSetupScreen(),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Register failed. Check connection"),
        ),
      );

    } finally {

      if (mounted) {
        setState(() => loading = false);
      }

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFEDD5),
              Color(0xFFF97316),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Container(
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      )
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Image.asset(
                        "assets/logo.png",
                        height: 80,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: name,
                        decoration: input("Full Name", Icons.person),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        decoration: input("Phone", Icons.phone),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: keyPass,
                        obscureText: true,
                        decoration: input("Secret Key", Icons.lock),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: email,
                        decoration: input("Email (optional)", Icons.email),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "This question will be used if you forget your password. Choose something only you know.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        decoration: input("Security Question", Icons.security),
                        items: [
                          "Your pet name?",
                          "Your birth city?",
                          "Your favorite teacher?"
                        ].map((q) {
                          return DropdownMenuItem(
                            value: q,
                            child: Text(q),
                          );
                        }).toList(),
                        onChanged: (value) {
                          securityQuestion = value ?? "";
                        },
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: securityAnswer,
                        decoration: input("Answer", Icons.lock_outline),
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: loading ? null : register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFF97316),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : const Text("Register"),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: loading
                            ? null
                            : () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Already have account? Login",
                          style: TextStyle(
                            color: Color(0xFF7C2D12),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration input(String label, IconData icon) {

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

}