import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() =>
      _AddVehicleScreenState();
}

class _AddVehicleScreenState
    extends State<AddVehicleScreen> {

  final number = TextEditingController();
  final type = TextEditingController();

  Future<void> addVehicle() async {

    if (number.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection("vehicles")
        .add({

      "phone": Session.phone,
      "vehicleNumber": number.text,
      "type": type.text,

    });

    number.clear();
    type.clear();
  }

  Future<void> deleteVehicle(String id) async {

    await FirebaseFirestore.instance
        .collection("vehicles")
        .doc(id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Add Vehicle"),
        backgroundColor: Colors.orange,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            /// INPUT

            TextField(
              controller: number,
              decoration:
              const InputDecoration(
                labelText:
                "Vehicle Number",
                border:
                OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: type,
              decoration:
              const InputDecoration(
                labelText:
                "Vehicle Type",
                border:
                OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: addVehicle,
              child:
              const Text("Add"),
            ),

            const SizedBox(height: 20),

            /// LIST

            Expanded(

              child: StreamBuilder(

                stream: FirebaseFirestore
                    .instance
                    .collection(
                    "vehicles")
                    .where(
                    "phone",
                    isEqualTo:
                    Session.phone)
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
                          "No Vehicles"),
                    );
                  }

                  return ListView.builder(

                    itemCount:
                    docs.length,

                    itemBuilder:
                        (context, index) {

                      var doc =
                      docs[index];

                      var data =
                      doc.data();

                      return Card(

                        child: ListTile(

                          title: Text(
                              data[
                              "vehicleNumber"] ??
                                  ""),

                          subtitle: Text(
                              data["type"] ??
                                  ""),

                          trailing:
                          IconButton(

                            icon:
                            const Icon(
                                Icons.delete,
                                color:
                                Colors.red),

                            onPressed: () {
                              deleteVehicle(
                                  doc.id);
                            },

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