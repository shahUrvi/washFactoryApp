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

  String category = "2W";
  String model = "";

  List<String> models = [];

  @override
  void initState() {
    super.initState();
    loadModels();
  }

  // ================= LOAD MODELS =================

  Future<void> loadModels() async {

    var data = await FirebaseFirestore
        .instance
        .collection("vehicle_models")
        .where("category",
        isEqualTo: category)
        .get();

    models.clear();

    for (var d in data.docs) {
      models.add(d["model"]);
    }

    if (models.isNotEmpty) {
      model = models.first;
    }

    setState(() {});
  }

  // ================= ADD =================

  Future<void> addVehicle() async {

    if (number.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection("vehicles")
        .add({

      "phone": Session.phone,
      "vehicleNumber": number.text,
      "category": category,
      "model": model,

    });

    number.clear();
  }

  // ================= DELETE =================

  Future<void> deleteVehicle(String id) async {

    await FirebaseFirestore.instance
        .collection("vehicles")
        .doc(id)
        .delete();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF4F5F7),

      appBar: AppBar(
        title:
        const Text("My Vehicles"),
        backgroundColor:
        Colors.orange,
      ),

      body: Padding(
        padding:
        const EdgeInsets.all(16),

        child: Column(

          children: [

            /// CATEGORY

            DropdownButtonFormField(

              value: category,

              decoration:
              const InputDecoration(
                labelText: "Category",
                border:
                OutlineInputBorder(),
              ),

              items: const [

                DropdownMenuItem(
                  value: "2W",
                  child: Text(
                      "2 Wheeler"),
                ),

                DropdownMenuItem(
                  value: "Car",
                  child: Text("Car"),
                ),

                DropdownMenuItem(
                  value: "3W",
                  child: Text(
                      "3 Wheeler"),
                ),

                DropdownMenuItem(
                  value: "Bus",
                  child: Text("Bus"),
                ),

              ],

              onChanged: (v) async {

                category = v!;

                await loadModels();
              },
            ),

            const SizedBox(height: 10),

            /// MODEL

            DropdownButtonFormField(

              value:
              models.isEmpty
                  ? null
                  : model,

              decoration:
              const InputDecoration(
                labelText: "Model",
                border:
                OutlineInputBorder(),
              ),

              items: models
                  .map(
                    (m) =>
                    DropdownMenuItem(
                      value: m,
                      child:
                      Text(m),
                    ),
              )
                  .toList(),

              onChanged: (v) {
                model = v!;
              },
            ),

            const SizedBox(height: 10),

            /// NUMBER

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

            /// BUTTON

            SizedBox(
              width: double.infinity,
              child:
              ElevatedButton(

                style:
                ElevatedButton
                    .styleFrom(
                  backgroundColor:
                  Colors.orange,
                ),

                onPressed:
                addVehicle,

                child:
                const Text(
                    "Add Vehicle"),
              ),
            ),

            const SizedBox(height: 15),

            /// LIST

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
                      child:
                      Text(
                          "No Vehicles"),
                    );
                  }

                  return ListView.builder(

                    itemCount:
                    docs.length,

                    itemBuilder:
                        (context,
                        index) {

                      var doc =
                      docs[index];

                      var data =
                      doc.data();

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

                            IconButton(

                              icon:
                              const Icon(
                                Icons.delete,
                                color:
                                Colors.red,
                              ),

                              onPressed:
                                  () {

                                deleteVehicle(
                                    doc.id);

                              },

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