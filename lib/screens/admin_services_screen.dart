import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminServicesScreen extends StatelessWidget {
  const AdminServicesScreen({super.key});

  // ================= DIALOG =================

  void serviceDialog(
      BuildContext context, {
        String? id,
        String name = "",
        String price = "",
      }) {
    TextEditingController nameC = TextEditingController(text: name);
    TextEditingController priceC = TextEditingController(text: price);

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,

          title: Text(
            id == null ? "Add Service" : "Edit Service",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: nameC,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.miscellaneous_services),
                  labelText: "Service Name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.currency_rupee),
                  labelText: "Price",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
              ),
              onPressed: () async {
                if (id == null) {
                  await FirebaseFirestore.instance
                      .collection("services")
                      .add({
                    "name": nameC.text,
                    "price": priceC.text,
                    "enabled": true,
                  });
                } else {
                  await FirebaseFirestore.instance
                      .collection("services")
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

  // ================= DELETE =================

  void deleteService(String id) async {
    await FirebaseFirestore.instance
        .collection("services")
        .doc(id)
        .delete();
  }

  // ================= TOGGLE =================

  void toggleService(String id, bool value) async {
    await FirebaseFirestore.instance
        .collection("services")
        .doc(id)
        .update({
      "enabled": !value,
    });
  }

  // ================= SERVICE CARD =================

  Widget serviceCard(BuildContext context, var doc) {
    var data = doc.data();
    bool isActive = data["enabled"];

    return Dismissible(
      key: Key(doc.id),
      direction: DismissDirection.endToStart,

      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),

      onDismissed: (_) => deleteService(doc.id),

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: const Offset(0, 3),
            )
          ],
        ),

        child: Row(
          children: [

            // ICON
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_car_wash,
                color: Color(0xFFFF7A00),
              ),
            ),

            const SizedBox(width: 12),

            // DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    data["name"],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    "₹${data["price"]}",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 6),

                  // STATUS BADGE
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isActive ? "Active" : "Disabled",
                      style: TextStyle(
                        color: isActive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SWITCH
            Switch(
              activeColor: const Color(0xFFFF7A00),
              value: isActive,
              onChanged: (v) {
                toggleService(doc.id, isActive);
              },
            ),

            // EDIT
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: () {
                serviceDialog(
                  context,
                  id: doc.id,
                  name: data["name"],
                  price: data["price"],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Services"),
        backgroundColor: const Color(0xFF6D4C41),
        elevation: 1,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF7A00),
        onPressed: () => serviceDialog(context),
        icon: const Icon(Icons.add),
        label: const Text("Add Service"),
      ),

      body: StreamBuilder(
        stream:
        FirebaseFirestore.instance.collection("services").snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.miscellaneous_services,
                      size: 70, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    "No Services Available",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (c, i) => serviceCard(context, docs[i]),
          );
        },
      ),
    );
  }
}