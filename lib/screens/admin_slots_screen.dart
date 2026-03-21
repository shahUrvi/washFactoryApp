import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSlotsScreen extends StatelessWidget {
  const AdminSlotsScreen({super.key});

  /// ADD / EDIT SLOT

  void slotDialog(
      BuildContext context, {
        String? id,
        String time = "",
        String limit = "3",
      }) {
    TextEditingController timeC =
    TextEditingController(text: time);

    TextEditingController limitC =
    TextEditingController(text: limit);

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text(
              id == null
                  ? "Add Slot"
                  : "Edit Slot"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: timeC,
                decoration:
                const InputDecoration(
                  labelText:
                  "Time (10 AM)",
                ),
              ),

              TextField(
                controller: limitC,
                keyboardType:
                TextInputType.number,
                decoration:
                const InputDecoration(
                  labelText:
                  "Limit",
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child:
              const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                if (id == null) {

                  await FirebaseFirestore
                      .instance
                      .collection(
                      "slots")
                      .add({

                    "time":
                    timeC.text,
                    "limit":
                    int.parse(
                        limitC.text),
                    "enabled":
                    true,

                  });

                } else {

                  await FirebaseFirestore
                      .instance
                      .collection(
                      "slots")
                      .doc(id)
                      .update({

                    "time":
                    timeC.text,
                    "limit":
                    int.parse(
                        limitC.text),

                  });

                }

                Navigator.pop(
                    context);
              },
              child:
              const Text(
                  "Save"),
            ),
          ],
        );
      },
    );
  }

  void deleteSlot(String id) async {
    await FirebaseFirestore
        .instance
        .collection("slots")
        .doc(id)
        .delete();
  }

  void toggleSlot(
      String id,
      bool value) async {
    await FirebaseFirestore
        .instance
        .collection("slots")
        .doc(id)
        .update({
      "enabled": !value,
    });
  }

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Slots"),
        backgroundColor:
        Colors.orange,
      ),

      floatingActionButton:
      FloatingActionButton(
        backgroundColor:
        Colors.orange,
        onPressed: () {
          slotDialog(context);
        },
        child:
        const Icon(
            Icons.add),
      ),

      body: StreamBuilder(
        stream:
        FirebaseFirestore
            .instance
            .collection(
            "slots")
            .snapshots(),
        builder:
            (context,
            snapshot) {

          if (!snapshot
              .hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          var docs =
              snapshot
                  .data!
                  .docs;

          return ListView.builder(
            itemCount:
            docs.length,
            itemBuilder:
                (c, i) {

              var doc =
              docs[i];

              var data =
              doc.data();

              return Card(
                child:
                ListTile(

                  title: Text(
                      data["time"]),

                  subtitle: Text(
                      "Limit: ${data["limit"]}"),

                  leading:
                  Switch(
                    value: data[
                    "enabled"],
                    onChanged:
                        (v) {
                      toggleSlot(
                          doc.id,
                          data[
                          "enabled"]);
                    },
                  ),

                  trailing:
                  Row(
                    mainAxisSize:
                    MainAxisSize
                        .min,
                    children: [

                      IconButton(
                        icon:
                        const Icon(
                            Icons.edit),
                        onPressed:
                            () {
                          slotDialog(
                            context,
                            id: doc.id,
                            time: data[
                            "time"],
                            limit: data[
                            "limit"]
                                .toString(),
                          );
                        },
                      ),

                      IconButton(
                        icon:
                        const Icon(
                            Icons.delete),
                        onPressed:
                            () {
                          deleteSlot(
                              doc.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}