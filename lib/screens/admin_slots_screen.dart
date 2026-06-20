import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSlotsScreen extends StatelessWidget {
  const AdminSlotsScreen({super.key});

  // ================= DIALOG =================

  void slotDialog(
      BuildContext context, {
        String? id,
        String time = "",
        String limit = "3",
      }) {
    TextEditingController timeC = TextEditingController(text: time);
    TextEditingController limitC = TextEditingController(text: limit);

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,

          title: Text(
            id == null ? "Add Slot" : "Edit Slot",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: timeC,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.access_time),
                  labelText: "Time",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: limitC,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.people),
                  labelText: "Limit",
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
                int lim = int.tryParse(limitC.text) ?? 1;

                if (id == null) {
                  await FirebaseFirestore.instance.collection("slots").add({
                    "time": timeC.text,
                    "limit": lim,
                    "enabled": true,
                  });
                } else {
                  await FirebaseFirestore.instance
                      .collection("slots")
                      .doc(id)
                      .update({
                    "time": timeC.text,
                    "limit": lim,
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

  void deleteSlot(String id) async {
    await FirebaseFirestore.instance.collection("slots").doc(id).delete();
  }

  // ================= TOGGLE =================

  void toggleSlot(String id, bool value) async {
    await FirebaseFirestore.instance.collection("slots").doc(id).update({
      "enabled": !value,
    });
  }

  // ================= SLOT CARD =================

  Widget slotCard(BuildContext context, var doc) {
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

      onDismissed: (_) => deleteSlot(doc.id),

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
                Icons.access_time,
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
                    data["time"],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    "Limit: ${data["limit"]}",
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
                toggleSlot(doc.id, isActive);
              },
            ),

            // EDIT
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: () {
                slotDialog(
                  context,
                  id: doc.id,
                  time: data["time"],
                  limit: data["limit"].toString(),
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
        title: const Text("Slots"),
        backgroundColor: const Color(0xFF6D4C41),
        elevation: 1,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF7A00),
        onPressed: () => slotDialog(context),
        icon: const Icon(Icons.add),
        label: const Text("Add Slot"),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("slots").snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          // 🔥 IMPORTANT: SORT TIME (optional improvement)
          docs.sort((a, b) =>
              a["time"].toString().compareTo(b["time"].toString()));

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.schedule, size: 70, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    "No Slots Available",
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
            itemBuilder: (c, i) => slotCard(context, docs[i]),
          );
        },
      ),
    );
  }
}