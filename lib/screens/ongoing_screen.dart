import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/session.dart';

class OngoingScreen extends StatelessWidget {
  const OngoingScreen({super.key});

  // ================= COLOR =================

  Color getColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;

      case "approved":
      case "accepted":
        return Colors.blue;

      case "changed":
        return Colors.purple;

      case "waiting":
        return Colors.black54;

      default:
        return Colors.grey;
    }
  }

  bool isActive(String status) {
    return status == "pending" ||
        status == "approved" ||
        status == "accepted" ||
        status == "changed" ||
        status == "waiting";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(
        title: const Text("Ongoing Services"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("bookings")
            .where(
          "phone",
          isEqualTo: Session.phone,
        )
            .orderBy(
          "time",
          descending: true,
        )
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          var docs = snapshot.data!.docs;

          List active = docs.where((d) {
            String status = d["status"] ?? "";
            return isActive(status);
          }).toList();

          if (active.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.build_circle,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "No ongoing services",
                    style:
                    TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:
            const EdgeInsets.all(12),
            itemCount: active.length,
            itemBuilder:
                (context, index) {

              var data =
              active[index].data();

              String status =
                  data["status"] ?? "";

              String message =
                  data["message"] ?? "";

              String before =
                  data["beforeImage"] ?? "";

              String after =
                  data["afterImage"] ?? "";

              return Container(
                margin:
                const EdgeInsets.only(
                    bottom: 12),
                padding:
                const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                      12),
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
                  CrossAxisAlignment
                      .start,
                  children: [

                    /// VEHICLE

                    Text(
                      data["vehicleNumber"] ??
                          "",
                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(
                        height: 6),

                    Text(
                        "Service: ${data["service"] ?? ""}"),

                    Text(
                        "Price: ₹${data["price"] ?? ""}"),

                    Text(
                        "Date: ${data["date"] ?? ""}"),

                    Text(
                        "Slot: ${data["slot"] ?? ""}"),

                    const SizedBox(
                        height: 6),

                    /// STATUS

                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        getColor(
                            status),
                        borderRadius:
                        BorderRadius
                            .circular(
                            20),
                      ),
                      child: Text(
                        status
                            .toUpperCase(),
                        style:
                        const TextStyle(
                          color:
                          Colors.white,
                          fontWeight:
                          FontWeight
                              .bold,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 8),

                    /// BEFORE / AFTER IMAGE

                    if (before.isNotEmpty ||
                        after.isNotEmpty)

                      Row(
                        children: [

                          if (before
                              .isNotEmpty)
                            Expanded(
                              child:
                              Column(
                                children: [
                                  const Text(
                                      "Before"),
                                  Image.network(
                                    before,
                                    height:
                                    120,
                                    fit: BoxFit
                                        .cover,
                                  ),
                                ],
                              ),
                            ),

                          if (after
                              .isNotEmpty)
                            Expanded(
                              child:
                              Column(
                                children: [
                                  const Text(
                                      "After"),
                                  Image.network(
                                    after,
                                    height:
                                    120,
                                    fit: BoxFit
                                        .cover,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                    const SizedBox(
                        height: 8),

                    /// MESSAGE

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
                          color: Colors
                              .grey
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