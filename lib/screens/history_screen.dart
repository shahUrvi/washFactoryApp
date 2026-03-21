import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color getColor(String status) {

    switch (status) {

      case "pending":
        return Colors.orange;

      case "approved":   // fixed
        return Colors.blue;

      case "completed":
        return Colors.green;

      case "rejected":
        return Colors.red;

      case "changed":
        return Colors.purple;

      case "cancelled":
        return Colors.grey;

      case "waiting":   // added
        return Colors.black54;

      default:
        return Colors.black;

    }

  }

  Future<void> cancelBooking(String id) async {

    await FirebaseFirestore.instance
        .collection("bookings")
        .doc(id)
        .update({

      "status": "cancelled",
      "message": "Cancelled by customer",

    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("History"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance
            .collection("bookings")
            .where(
            "phone",
            isEqualTo: Session.phone)
            .orderBy(
            "time",
            descending: true)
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
              child: Text(
                  "No history"),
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

              String status =
                  data["status"] ?? "";

              String message =
                  data["message"] ?? "";

              return Card(

                margin:
                const EdgeInsets.all(10),

                child: Padding(
                  padding:
                  const EdgeInsets.all(10),

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(
                        data["vehicleNumber"] ?? "",
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(
                          height: 5),

                      Text(
                          "Service: ${data["service"] ?? ""}"),

                      Text(
                          "Price: ₹${data["price"] ?? ""}"),

                      Text(
                          "Date: ${data["date"] ?? ""}"),

                      Text(
                          "Slot: ${data["slot"] ?? ""}"),

                      const SizedBox(
                          height: 5),

                      Container(

                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4),

                        decoration:
                        BoxDecoration(

                          color:
                          getColor(
                              status),

                          borderRadius:
                          BorderRadius.circular(
                              6),

                        ),

                        child: Text(
                          status,
                          style:
                          const TextStyle(
                            color:
                            Colors.white,
                          ),
                        ),

                      ),

                      const SizedBox(
                          height: 6),

                      if (message
                          .isNotEmpty)

                        Container(

                          width:
                          double.infinity,

                          padding:
                          const EdgeInsets
                              .all(8),

                          decoration:
                          BoxDecoration(

                            color:
                            Colors.black12,

                            borderRadius:
                            BorderRadius
                                .circular(
                                6),

                          ),

                          child: Text(
                            message,
                            style:
                            const TextStyle(
                              fontSize: 13,
                            ),
                          ),

                        ),

                      const SizedBox(
                          height: 8),

                      /// fixed here

                      if (status == "pending" ||
                          status == "approved")

                        ElevatedButton(

                          style:
                          ElevatedButton
                              .styleFrom(
                            backgroundColor:
                            Colors.red,
                          ),

                          onPressed: () {
                            cancelBooking(
                                doc.id);
                          },

                          child:
                          const Text(
                              "Cancel Booking"),

                        )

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