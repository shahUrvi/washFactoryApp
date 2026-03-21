import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class OngoingScreen extends StatelessWidget {
  const OngoingScreen({super.key});

  Color getColor(String status) {

    if (status == "pending") return Colors.orange;
    if (status == "accepted") return Colors.blue;
    if (status == "changed") return Colors.purple;

    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Ongoing Services"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance
            .collection("bookings")
            .where("phone", isEqualTo: Session.phone)
            .orderBy("time", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No ongoing services"),
            );
          }

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder: (context, index) {

              var doc = docs[index];
              var data = doc.data();

              String status = data["status"] ?? "";
              String message = data["message"] ?? "";

              /// show only active bookings

              if (status != "pending" &&
                  status != "accepted" &&
                  status != "changed") {
                return const SizedBox();
              }

              return Card(

                margin: const EdgeInsets.all(10),

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      /// VEHICLE

                      Text(
                        data["vehicleNumber"] ?? "",
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 5),

                      /// DETAILS

                      Text(
                          "Service: ${data["service"] ?? ""}"),

                      Text(
                          "Price: ₹${data["price"] ?? ""}"),

                      Text(
                          "Date: ${data["date"] ?? ""}"),

                      Text(
                          "Slot: ${data["slot"] ?? ""}"),

                      const SizedBox(height: 6),

                      /// STATUS

                      Container(

                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4),

                        decoration: BoxDecoration(
                          color: getColor(status),
                          borderRadius:
                          BorderRadius.circular(6),
                        ),

                        child: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),

                      ),

                      const SizedBox(height: 6),

                      /// MESSAGE

                      if (message.isNotEmpty)

                        Container(

                          width: double.infinity,

                          padding:
                          const EdgeInsets.all(8),

                          decoration: BoxDecoration(
                            color: Colors.black12,
                            borderRadius:
                            BorderRadius.circular(6),
                          ),

                          child: Text(
                            message,
                            style:
                            const TextStyle(
                              fontSize: 13,
                            ),
                          ),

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