import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color getColor(String status) {

    switch (status) {

      case "pending":
        return Colors.orange;

      case "approved":
        return Colors.blue;

      case "completed":
        return Colors.green;

      case "rejected":
        return Colors.red;

      case "changed":
        return Colors.purple;

      case "cancelled":
        return Colors.grey;

      case "waiting":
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

      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(
        title: const Text("Service History"),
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
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [

                  Icon(
                    Icons.history,
                    size: 60,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 10),

                  Text(
                    "No booking yet",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  )

                ],
              ),
            );
          }

          return ListView.builder(

            padding:
            const EdgeInsets.all(10),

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

              String before =
                  data["beforeImage"] ?? "";

              String after =
                  data["afterImage"] ?? "";

              int rating =
                  data["rating"] ?? 0;

              String review =
                  data["review"] ?? "";

              return Container(

                margin:
                const EdgeInsets.only(
                    bottom: 12),

                padding:
                const EdgeInsets.all(12),

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(12),

                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 8,
                      color:
                      Colors.black12,
                    )
                  ],

                ),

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

                    const SizedBox(height: 6),

                    Text(
                        "Service: ${data["service"] ?? ""}"),

                    Text(
                        "Price: ₹${data["price"] ?? ""}"),

                    Text(
                        "Date: ${data["date"] ?? ""}"),

                    Text(
                        "Slot: ${data["slot"] ?? ""}"),

                    const SizedBox(height: 6),

                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                          horizontal: 10,
                          vertical: 4),

                      decoration:
                      BoxDecoration(

                        color:
                        getColor(
                            status),

                        borderRadius:
                        BorderRadius.circular(
                            20),

                      ),

                      child: Text(
                        status.toUpperCase(),
                        style:
                        const TextStyle(
                          color:
                          Colors.white,
                          fontSize: 12,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    if (before.isNotEmpty ||
                        after.isNotEmpty)

                      Row(
                        children: [

                          if (before.isNotEmpty)
                            Expanded(
                              child: Column(
                                children: [
                                  const Text("Before"),
                                  Image.network(
                                    before,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ],
                              ),
                            ),

                          if (after.isNotEmpty)
                            Expanded(
                              child: Column(
                                children: [
                                  const Text("After"),
                                  Image.network(
                                    after,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                    const SizedBox(height: 8),

                    if (rating > 0)

                      Row(
                        children: List.generate(
                          rating,
                              (i) => const Icon(
                            Icons.star,
                            color: Colors.orange,
                            size: 18,
                          ),
                        ),
                      ),

                    if (review.isNotEmpty)

                      Text(
                        review,
                        style:
                        const TextStyle(
                          fontSize: 13,
                        ),
                      ),

                    const SizedBox(height: 8),

                    if (message.isNotEmpty)

                      Container(
                        width:
                        double.infinity,
                        padding:
                        const EdgeInsets
                            .all(8),
                        decoration:
                        BoxDecoration(
                          color: Colors.grey
                              .shade200,
                          borderRadius:
                          BorderRadius
                              .circular(
                              8),
                        ),
                        child: Text(
                          message,
                          style:
                          const TextStyle(
                            fontSize: 13,
                          ),
                        ),
                      ),

                    const SizedBox(height: 8),

                    if (status == "pending" ||
                        status == "approved")

                      SizedBox(
                        width: double.infinity,
                        child:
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
                        ),
                      )

                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}