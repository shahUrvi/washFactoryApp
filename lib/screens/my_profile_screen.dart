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

  Future<void> loadUser() async {

    var q = await FirebaseFirestore.instance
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

  Future<void> saveUser() async {

    var q = await FirebaseFirestore.instance
        .collection("users")
        .where(
      "phone",
      isEqualTo: Session.phone,
    )
        .get();

    if (q.docs.isNotEmpty) {

      await FirebaseFirestore.instance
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

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.orange,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(

          children: [

            Card(
              elevation: 3,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(12),
              ),

              child: Padding(
                padding:
                const EdgeInsets.all(15),

                child: Column(

                  children: [

                    const Icon(
                      Icons.person,
                      size: 70,
                      color: Colors.orange,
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
                          FontWeight
                              .bold,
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
                      Session.phone ?? "",
                      style:
                      const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    if (!editing)

                      ElevatedButton(

                        onPressed: () {
                          setState(() {
                            editing =
                            true;
                          });
                        },

                        child:
                        const Text(
                            "Edit Profile"),
                      )

                    else

                      Row(

                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,

                        children: [

                          ElevatedButton(
                            onPressed:
                            saveUser,
                            child:
                            const Text(
                                "Save"),
                          ),

                          const SizedBox(
                              width: 10),

                          TextButton(
                            onPressed: () {
                              setState(() {
                                editing =
                                false;
                                loadUser();
                              });
                            },
                            child:
                            const Text(
                                "Cancel"),
                          ),

                        ],

                      ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// VEHICLES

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

            Expanded(

              child: StreamBuilder(

                stream: FirebaseFirestore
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
                      child: Text(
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

                      return Card(

                        child: ListTile(

                          leading:
                          const Icon(
                            Icons
                                .directions_car,
                            color:
                            Colors.orange,
                          ),

                          title: Text(
                            data[
                            "vehicleNumber"] ??
                                "",
                          ),

                          subtitle: Text(
                            data["type"] ??
                                "",
                          ),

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