import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'forgot_password_screen.dart';
import '../utils/session.dart';
import 'home_screen.dart';
import 'admin_home_screen.dart';
import 'profile_setup_screen.dart';
import 'signup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final phone = TextEditingController();
  final keyPass = TextEditingController();
  @override
  void initState() {
    super.initState();
    loadSavedPhone(); // ✅ THIS WAS MISSING
  }
  bool loading = false;

  Future<void> login() async {

    if (loading) return;

    String p = phone.text.trim();
    String k = keyPass.text.trim();

    if (p.isEmpty || k.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter phone & key")),
      );
      return;
    }

    setState(() => loading = true);

    try {

      var userCheck = await FirebaseFirestore.instance
          .collection("users")
          .where("phone", isEqualTo: p)
          .get();

      if (userCheck.docs.isEmpty) {

        setState(() => loading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Not registered")),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SignupScreen(),
          ),
        );

        return;
      }

      var loginCheck = await FirebaseFirestore.instance
          .collection("users")
          .where("phone", isEqualTo: p)
          .where("key", isEqualTo: k)
          .get();

      if (loginCheck.docs.isEmpty) {

        setState(() => loading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid key")),
        );

        return;
      }

      var user = loginCheck.docs.first.data();

      Session.phone = user["phone"];
      Session.role = user["role"];
      Session.profileDone = user["profileDone"];
      Session.name = user["name"];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("phone", p);
      if (Session.role == "admin") {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminHomeScreen(),
          ),
        );

      } else if (!Session.profileDone) {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const ProfileSetupScreen(),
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

    } catch (e) {

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login error")),
      );
    }
  }

  InputDecoration input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
  Future<void> loadSavedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedPhone = prefs.getString("phone");

    if (savedPhone != null) {
      phone.text = savedPhone;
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

        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Container(

              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    color: Colors.black12,
                  )
                ],
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Image.asset(
                    "assets/logo.png",
                    height: 90,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Welcome",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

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

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : const Text(
                        "Login",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SignupScreen(),
                        ),
                      );

                    },
                    child: const Text("Create Account"),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text("Forgot Key?"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}