import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminServicesScreen extends StatelessWidget {
  const AdminServicesScreen({super.key});

  /// ADD / EDIT DIALOG

  void serviceDialog(
      BuildContext context,
      {String? id,
        String name = "",
        String price = ""}) {

    TextEditingController nameC =
    TextEditingController(text: name);

    TextEditingController priceC =
    TextEditingController(text: price);

    showDialog(
      context: context,
      builder: (c) {

        return AlertDialog(

          title: Text(
              id == null
                  ? "Add Service"
                  : "Edit Service"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: nameC,
                decoration:
                const InputDecoration(
                  labelText: "Name",
                ),
              ),

              TextField(
                controller: priceC,
                keyboardType:
                TextInputType.number,
                decoration:
                const InputDecoration(
                  labelText: "Price",
                ),
              ),

            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                if (id == null) {

                  await FirebaseFirestore
                      .instance
                      .collection(
                      "services")
                      .add({

                    "name": nameC.text,
                    "price": priceC.text,
                    "enabled": true,

                  });

                } else {

                  await FirebaseFirestore
                      .instance
                      .collection(
                      "services")
                      .doc(id)
                      .update({

                    "name": nameC.text,
                    "price": priceC.text,

                  });

                }

                Navigator.pop(context);

              },
              child: const Text("Save"),
            ),

          ],
        );

      },
    );

  }

  /// DELETE

  void deleteService(String id) async {

    await FirebaseFirestore.instance
        .collection("services")
        .doc(id)
        .delete();

  }

  /// ENABLE / DISABLE

  void toggleService(
      String id,
      bool value) async {

    await FirebaseFirestore.instance
        .collection("services")
        .doc(id)
        .update({

      "enabled": !value,

    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Services"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore
            .instance
            .collection("services")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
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
              Text("No services"),
            );
          }

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder:
                (context, index) {

              var doc =
              docs[index];

              var data =
              doc.data();

              return Card(

                margin:
                const EdgeInsets.all(8),

                child: ListTile(

                  title: Text(
                      data["name"]),

                  subtitle: Text(
                      "₹${data["price"]}"),

                  leading: Switch(

                    value:
                    data["enabled"],

                    onChanged: (v) {
                      toggleService(
                          doc.id,
                          data[
                          "enabled"]);
                    },

                  ),

                  trailing: Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [

                      IconButton(
                        icon:
                        const Icon(
                            Icons.edit),
                        onPressed: () {
                          serviceDialog(
                            context,
                            id: doc.id,
                            name:
                            data["name"],
                            price:
                            data["price"],
                          );
                        },
                      ),

                      IconButton(
                        icon:
                        const Icon(
                            Icons.delete),
                        onPressed: () {
                          deleteService(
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

      floatingActionButton:
      FloatingActionButton(

        backgroundColor:
        Colors.orange,

        onPressed: () {
          serviceDialog(context);
        },

        child:
        const Icon(Icons.add),

      ),

    );

  }
}