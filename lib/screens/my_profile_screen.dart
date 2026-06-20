import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() =>
      _MyProfileScreenState();
}

class _MyProfileScreenState
    extends State<MyProfileScreen> {

  final nameController =
  TextEditingController();

  bool editing = false;

  // ================= LOAD =================

  Future<void> loadUser() async {

    var q = await FirebaseFirestore
        .instance
        .collection("users")
        .where(
      "phone",
      isEqualTo: Session.phone,
    )
        .get();

    if (q.docs.isNotEmpty) {

      nameController.text =
          q.docs.first["name"] ?? "";

    }

    setState(() {});
  }

  // ================= SAVE =================

  Future<void> saveUser() async {

    var q = await FirebaseFirestore
        .instance
        .collection("users")
        .where(
      "phone",
      isEqualTo: Session.phone,
    )
        .get();

    if (q.docs.isNotEmpty) {

      await FirebaseFirestore
          .instance
          .collection("users")
          .doc(q.docs.first.id)
          .update({

        "name": nameController.text,

      });

      Session.name =
          nameController.text;

    }

    editing = false;

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF4F5F7),

      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.orange,
      ),

      body: Padding(
        padding:
        const EdgeInsets.all(12),

        child: Column(

          children: [

            /// PROFILE CARD

            Container(

              padding:
              const EdgeInsets.all(16),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                BorderRadius.circular(16),

                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black12,
                  )
                ],

              ),

              child: Column(

                children: [

                  const CircleAvatar(
                    radius: 40,
                    backgroundColor:
                    Colors.orange,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  if (!editing)

                    Text(
                      nameController.text,
                      style:
                      const TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    )

                  else

                    TextField(
                      controller:
                      nameController,
                      decoration:
                      const InputDecoration(
                        labelText:
                        "Name",
                      ),
                    ),

                  const SizedBox(
                      height: 5),

                  Text(
                    Session.phone,
                    style:
                    const TextStyle(
                      color:
                      Colors.grey,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  if (!editing)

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

                          setState(() {
                            editing =
                            true;
                          });

                        },

                        child:
                        const Text(
                            "Edit Profile"),
                      ),
                    )

                  else

                    Row(

                      children: [

                        Expanded(
                          child:
                          ElevatedButton(

                            onPressed:
                            saveUser,

                            child:
                            const Text(
                                "Save"),
                          ),
                        ),

                        const SizedBox(
                            width: 10),

                        Expanded(
                          child:
                          OutlinedButton(

                            onPressed: () {

                              editing =
                              false;

                              loadUser();

                            },

                            child:
                            const Text(
                                "Cancel"),
                          ),
                        ),

                      ],
                    ),

                ],
              ),
            ),

            const SizedBox(height: 15),

            /// VEHICLES TITLE

            const Align(
              alignment:
              Alignment.centerLeft,
              child: Text(
                "My Vehicles",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// VEHICLES LIST

            Expanded(

              child: StreamBuilder(

                stream:
                FirebaseFirestore
                    .instance
                    .collection(
                    "vehicles")
                    .where(
                  "phone",
                  isEqualTo:
                  Session.phone,
                )
                    .snapshots(),

                builder:
                    (context, snapshot) {

                  if (!snapshot
                      .hasData) {

                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  var docs =
                      snapshot.data!.docs;

                  if (docs.isEmpty) {

                    return const Center(
                      child:
                      Text(
                          "No vehicles"),
                    );
                  }

                  return ListView.builder(

                    itemCount:
                    docs.length,

                    itemBuilder:
                        (context, index) {

                      var data =
                      docs[index]
                          .data();

                      return Container(

                        margin:
                        const EdgeInsets
                            .only(
                            bottom: 10),

                        padding:
                        const EdgeInsets
                            .all(12),

                        decoration:
                        BoxDecoration(

                          color:
                          Colors.white,

                          borderRadius:
                          BorderRadius
                              .circular(
                              12),

                          boxShadow: const [
                            BoxShadow(
                              blurRadius:
                              6,
                              color:
                              Colors.black12,
                            )
                          ],

                        ),

                        child: Row(

                          children: [

                            const Icon(
                              Icons
                                  .directions_car,
                              color:
                              Colors.orange,
                            ),

                            const SizedBox(
                                width: 10),

                            Expanded(

                              child:
                              Column(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  Text(
                                    data[
                                    "vehicleNumber"],
                                    style:
                                    const TextStyle(
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                      "${data["category"]} - ${data["model"]}"),

                                ],
                              ),
                            ),

                          ],
                        ),
                      );

                    },
                  );

                },

              ),

            ),

          ],

        ),

      ),

    );
  }
}