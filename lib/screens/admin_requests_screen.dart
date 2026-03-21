import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  Future<void> updateStatus(
      String id,
      String status,
      String message,
      ) async {
    await FirebaseFirestore.instance
        .collection("bookings")
        .doc(id)
        .update({
      "status": status,
      "message": message,
    });
  }

  void messageDialog(
      BuildContext context,
      String id,
      String status,
      ) {
    TextEditingController msg = TextEditingController();

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text("Message"),
          content: TextField(
            controller: msg,
            decoration: const InputDecoration(
              labelText: "Message for customer",
            ),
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
                await updateStatus(
                  id,
                  status,
                  msg.text,
                );
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void changeDialog(
      BuildContext context,
      String id,
      String currentSlot,
      String currentDate,
      ) {
    TextEditingController slot =
    TextEditingController(text: currentSlot);

    TextEditingController date =
    TextEditingController(text: currentDate);

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text("Change Slot / Date"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: date,
                decoration:
                const InputDecoration(
                  labelText: "Date",
                ),
              ),
              TextField(
                controller: slot,
                decoration:
                const InputDecoration(
                  labelText: "Slot",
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
                await FirebaseFirestore
                    .instance
                    .collection("bookings")
                    .doc(id)
                    .update({
                  "date": date.text,
                  "slot": slot.text,
                  "status": "changed",
                  "message":
                  "Slot changed by admin",
                });

                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Color statusColor(String s) {
    if (s == "pending") return Colors.orange;
    if (s == "approved") return Colors.green;
    if (s == "waiting") return Colors.grey;
    if (s == "rejected") return Colors.red;
    if (s == "completed") return Colors.blue;
    return Colors.black;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Requests"),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("bookings")
            .orderBy("time", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No requests"),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder:
                (context, index) {
              var doc = docs[index];
              var data = doc.data();

              return Card(
                margin:
                const EdgeInsets.all(10),
                child: Padding(
                  padding:
                  const EdgeInsets.all(
                      10),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [

                      Text(
                        data["name"],
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight
                              .bold,
                          fontSize: 16,
                        ),
                      ),

                      if (data["firstBooking"] ==
                          true)
                        const Text(
                          "FIRST BOOKING ⚠",
                          style:
                          TextStyle(
                            color:
                            Colors.red,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),

                      Text(
                          "Vehicle: ${data["vehicleNumber"]}"),

                      Text(
                          "Service: ${data["service"]}"),

                      Text(
                          "Date: ${data["date"]}"),

                      Text(
                          "Slot: ${data["slot"]}"),

                      Text(
                        "Status: ${data["status"]}",
                        style:
                        TextStyle(
                          color: statusColor(
                              data["status"]),
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),

                      Text(
                          "Message: ${data["message"] ?? ""}"),

                      const SizedBox(
                          height: 10),

                      if (data["status"] !=
                          "waiting")
                        Wrap(
                          spacing: 5,
                          children: [

                            ElevatedButton(
                              onPressed: () {
                                messageDialog(
                                  context,
                                  doc.id,
                                  "approved",
                                );
                              },
                              child:
                              const Text(
                                  "Accept"),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                messageDialog(
                                  context,
                                  doc.id,
                                  "rejected",
                                );
                              },
                              child:
                              const Text(
                                  "Reject"),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                messageDialog(
                                  context,
                                  doc.id,
                                  "completed",
                                );
                              },
                              child:
                              const Text(
                                  "Done"),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                changeDialog(
                                  context,
                                  doc.id,
                                  data["slot"],
                                  data["date"],
                                );
                              },
                              child:
                              const Text(
                                  "Change"),
                            ),
                          ],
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