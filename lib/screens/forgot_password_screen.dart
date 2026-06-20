import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  final phone = TextEditingController();
  final answer = TextEditingController();
  final newKey = TextEditingController();

  String? question;
  String? correctAnswer;
  String? docId;

  bool loading = false;
  bool verified = false;

  // ================= GET QUESTION =================
  Future<void> fetchQuestion() async {

    var user = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: phone.text.trim())
        .get();

    if (user.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not found")),
      );
      return;
    }

    var data = user.docs.first.data();

    setState(() {
      question = data["securityQuestion"];
      correctAnswer = data["securityAnswer"];
      docId = user.docs.first.id;
    });
  }

  // ================= VERIFY =================
  void verifyAnswer() {
    if (answer.text.trim().toLowerCase() == correctAnswer) {
      setState(() {
        verified = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wrong answer")),
      );
    }
  }

  // ================= RESET =================
  Future<void> resetKey() async {

    await FirebaseFirestore.instance
        .collection("users")
        .doc(docId)
        .update({
      "key": newKey.text.trim(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Key updated successfully")),
    );

    Navigator.pop(context);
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

  // ================= UI =================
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

                  const Icon(
                    Icons.lock_reset,
                    size: 60,
                    color: Color(0xFFF97316),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Reset Key",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PHONE
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: input("Phone", Icons.phone),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: fetchQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF97316),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Get Question"),
                  ),

                  if (question != null) ...[

                    const SizedBox(height: 20),

                    Text(
                      "Q: $question",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: answer,
                      decoration: input("Answer", Icons.lock_outline),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: verifyAnswer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                      ),
                      child: const Text("Verify"),
                    ),
                  ],

                  if (verified) ...[

                    const SizedBox(height: 20),

                    TextField(
                      controller: newKey,
                      obscureText: true,
                      decoration: input("New Key", Icons.lock),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: resetKey,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                      ),
                      child: const Text("Reset Key"),
                    ),
                  ],

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}