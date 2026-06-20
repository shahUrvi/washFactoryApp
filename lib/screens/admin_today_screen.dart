import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTodayScreen extends StatelessWidget {
  const AdminTodayScreen({super.key});

  // ================= DATE CHECK =================

  bool isToday(dynamic date) {
    if (date == null) return false;

    DateTime d;

    if (date is Timestamp) {
      d = date.toDate();
    } else {
      d = DateTime.tryParse(date.toString()) ?? DateTime.now();
    }

    DateTime now = DateTime.now();

    return d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Today Bookings"),
        backgroundColor: const Color(0xFF6D4C41),
        elevation: 1,
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("bookings")
            .orderBy("time", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          var docs = snapshot.data!.docs;

          // ===== FILTER TODAY BOOKINGS =====

          var todayDocs = docs.where((doc) {
            var data = doc.data();
            return isToday(data["date"]);
          }).toList();

          // ===== EMPTY STATE =====

          if (todayDocs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Icon(
                    Icons.event_busy,
                    size: 60,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 10),

                  Text(
                    "No Bookings Today",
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

          // ===== LIST =====

          return ListView.builder(
            itemCount: todayDocs.length,
            itemBuilder: (context, index) {

              var doc = todayDocs[index];
              var data = doc.data();

              return Card(

                color: Colors.white,
                elevation: 3,
                margin: const EdgeInsets.all(10),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: ListTile(

                  title: Text(
                    data["name"] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 6),

                      Text(
                        "Vehicle: ${data["vehicleNumber"] ?? ""}",
                      ),

                      Text(
                        "Service: ${data["service"] ?? ""}",
                      ),

                      Text(
                        "Slot: ${data["slot"] ?? ""}",
                      ),

                      Text(
                        "Status: ${data["status"] ?? ""}",
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w500,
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