import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {

  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();

  final city = TextEditingController();
  final state = TextEditingController();

  final vehicleModel = TextEditingController();
  final vehicleNumber = TextEditingController();

  final notes = TextEditingController();

  String vehicleType = "Car";

  @override
  void initState() {
    super.initState();
    phone.text = Session.phone;
  }

  Future<void> saveProfile() async {

    var data = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: Session.phone)
        .get();

    if (data.docs.isNotEmpty) {

      var id = data.docs.first.id;

      await FirebaseFirestore.instance
          .collection("users")
          .doc(id)
          .update({

        "name": name.text,
        "email": email.text,
        "city": city.text,
        "state": state.text,
        "profileDone": true,

      });

      if (vehicleNumber.text.isNotEmpty) {

        await FirebaseFirestore.instance
            .collection("vehicles")
            .add({

          "phone": Session.phone,
          "vehicleType": vehicleType,
          "vehicleModel": vehicleModel.text,
          "vehicleNumber": vehicleNumber.text,
          "createdAt": Timestamp.now(),

        });

      }
    }

    Session.name = name.text;
    Session.profileDone = true;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
  }

  /// 🔥 COMMON INPUT STYLE
  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.orange),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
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

          child: SingleChildScrollView(

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(

                children: [

                  /// 🔥 HEADER
                  const Text(
                    "Complete Your Profile",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    "Just a few details to get started",
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 20),

                  /// 🔥 MAIN CARD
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// 🔥 PERSONAL SECTION
                        const Text(
                          "Personal Details",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),

                        const SizedBox(height: 15),

                        TextField(
                          controller: name,
                          decoration: inputDecoration("Full Name", Icons.person),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: phone,
                          enabled: false,
                          decoration: inputDecoration("Phone Number", Icons.phone),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: email,
                          decoration: inputDecoration("Email (optional)", Icons.email),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: city,
                          decoration: inputDecoration("City", Icons.location_city),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: state,
                          decoration: inputDecoration("State", Icons.map),
                        ),

                        const SizedBox(height: 20),

                        /// 🔥 VEHICLE SECTION
                        const Text(
                          "Vehicle Details",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),

                        const SizedBox(height: 15),

                        DropdownButtonFormField(
                          value: vehicleType,
                          decoration: inputDecoration("Vehicle Type", Icons.directions_car),
                          items: const [
                            DropdownMenuItem(value: "Car", child: Text("Car")),
                            DropdownMenuItem(value: "Bike", child: Text("Bike")),
                            DropdownMenuItem(value: "Scooter", child: Text("Scooter")),
                          ],
                          onChanged: (v) {
                            setState(() {
                              vehicleType = v!;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: vehicleModel,
                          decoration: inputDecoration("Vehicle Model", Icons.build),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: vehicleNumber,
                          decoration: inputDecoration("Vehicle Number", Icons.confirmation_number),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: notes,
                          decoration: inputDecoration("Notes (optional)", Icons.notes),
                        ),

                        const SizedBox(height: 25),

                        /// 🔥 SAVE BUTTON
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
                            onPressed: saveProfile,
                            child: const Text(
                              "Save Profile",
                              style: TextStyle(fontSize: 18),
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
    );
  }
}