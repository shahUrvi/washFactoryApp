import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/session.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState
    extends State<ProfileSetupScreen> {

  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();

  final city = TextEditingController();
  final state = TextEditingController();

  final vehicleModel = TextEditingController();
  final vehicleNumber = TextEditingController();

  String vehicleType = "Car";

  bool loading = false;

  List<String> models = [];

  @override
  void initState() {
    super.initState();

    phone.text = Session.phone;

    insertDefaultModels();
    loadModels();
    loadUserData();   // ✅ NEW
  }

  // ================= LOAD USER DATA =================

  Future<void> loadUserData() async {

    var data = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: Session.phone)
        .get();

    if (data.docs.isNotEmpty) {

      var user = data.docs.first.data();

      name.text = user["name"] ?? "";
      email.text = user["email"] ?? "";
      city.text = user["city"] ?? "";
    }
  }

  // ================= INSERT DEFAULT MODELS =================

  Future<void> insertDefaultModels() async {

    var col =
    FirebaseFirestore.instance
        .collection("vehicle_models");

    var data = await col.get();

    if (data.docs.isNotEmpty) return;

    List<Map<String, String>> list = [

      {"category": "Car", "model": "Swift"},
      {"category": "Car", "model": "WagonR"},
      {"category": "Car", "model": "i20"},
      {"category": "Car", "model": "Baleno"},

      {"category": "2W", "model": "Splendor"},
      {"category": "2W", "model": "Activa"},
      {"category": "2W", "model": "Jupiter"},

      {"category": "3W", "model": "Auto"},
      {"category": "Bus", "model": "MiniBus"},

    ];

    for (var v in list) {
      await col.add(v);
    }
  }

  // ================= LOAD MODELS =================

  Future<void> loadModels() async {

    var data = await FirebaseFirestore
        .instance
        .collection("vehicle_models")
        .where(
      "category",
      isEqualTo: vehicleType,
    )
        .get();

    models = data.docs
        .map((e) => e["model"].toString())
        .toList();

    if (mounted) setState(() {});
  }

  // ================= SAVE PROFILE =================

  Future<void> saveProfile() async {

    if (loading) return;

    if (name.text.trim().isEmpty ||
        city.text.trim().isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text("Fill required fields"),
        ),
      );

      return;
    }

    setState(() => loading = true);

    try {

      var data =
      await FirebaseFirestore.instance
          .collection("users")
          .where(
        "phone",
        isEqualTo: Session.phone,
      )
          .get();

      if (data.docs.isNotEmpty) {

        var id = data.docs.first.id;

        await FirebaseFirestore.instance
            .collection("users")
            .doc(id)
            .update({

          "name": name.text.trim(),
          "email": email.text.trim(),
          "city": city.text.trim(),
          "state": state.text.trim(),
          "profileDone": true,

        });
      }

      // SAVE VEHICLE

      if (vehicleNumber.text.trim().isNotEmpty) {

        await FirebaseFirestore.instance
            .collection("vehicles")
            .add({

          "phone": Session.phone,
          "category": vehicleType,
          "model": vehicleModel.text.trim(),
          "vehicleNumber":
          vehicleNumber.text.trim(),
          "createdAt": Timestamp.now(),

        });
      }

      Session.name = name.text.trim();
      Session.profileDone = true;

      SharedPreferences prefs =
      await SharedPreferences.getInstance();

      await prefs.setString(
          "phone", Session.phone);

      await prefs.setString(
          "role", Session.role);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
          const HomeScreen(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text("Error saving profile"),
        ),
      );

    } finally {

      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // ================= INPUT =================

  InputDecoration input(
      String label,
      IconData icon) {

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(12),
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFFFEDD5),

      body: SafeArea(

        child: Column(

          children: [

            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.only(
                top: 40,
                bottom: 25,
              ),
              decoration:
              const BoxDecoration(
                color:
                Color(0xFFF97316),
                borderRadius:
                BorderRadius.only(
                  bottomLeft:
                  Radius.circular(30),
                  bottomRight:
                  Radius.circular(30),
                ),
              ),
              child: const Column(
                children: [

                  Text(
                    "Complete Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Enter your details",
                    style: TextStyle(
                      color:
                      Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child:
              SingleChildScrollView(
                padding:
                const EdgeInsets.all(20),

                child: Container(

                  padding:
                  const EdgeInsets.all(20),

                  decoration:
                  BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 10,
                        color:
                        Colors.black12,
                      )
                    ],
                  ),

                  child: Column(
                    children: [

                      TextField(
                        controller: name,
                        decoration:
                        input(
                          "Name",
                          Icons.person,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: phone,
                        enabled: false,
                        decoration:
                        input(
                          "Phone",
                          Icons.phone,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: email,
                        decoration:
                        input(
                          "Email",
                          Icons.email,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: city,
                        decoration:
                        input(
                          "City",
                          Icons.location_city,
                        ),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField(
                        value: vehicleType,
                        items: const [

                          DropdownMenuItem(
                            value: "Car",
                            child: Text("Car"),
                          ),

                          DropdownMenuItem(
                            value: "2W",
                            child: Text("2 Wheeler"),
                          ),

                          DropdownMenuItem(
                            value: "3W",
                            child: Text("3 Wheeler"),
                          ),

                          DropdownMenuItem(
                            value: "Bus",
                            child: Text("Bus"),
                          ),
                        ],
                        onChanged: (v) async {
                          vehicleType = v!;
                          await loadModels();
                        },
                        decoration:
                        input(
                          "Vehicle Type",
                          Icons.directions_car,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller:
                        vehicleModel,
                        decoration:
                        input(
                          "Vehicle Model",
                          Icons.build,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller:
                        vehicleNumber,
                        decoration:
                        input(
                          "Vehicle Number",
                          Icons.confirmation_number,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(

                          onPressed:
                          loading
                              ? null
                              : saveProfile,

                          style:
                          ElevatedButton
                              .styleFrom(
                            backgroundColor:
                            const Color(
                                0xFFF97316),
                            elevation: 3,
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(
                                  12),
                            ),
                          ),

                          child:
                          const Text(
                            "Save Profile",
                            style:
                            TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}