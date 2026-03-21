import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTodayScreen extends StatelessWidget {
  const AdminTodayScreen({super.key});

  bool isToday(String date) {

    DateTime now = DateTime.now();

    return date.contains(
        "${now.day}/${now.month}/${now.year}");
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Today Bookings"),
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

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder: (context, index) {

              var doc = docs[index];
              var data = doc.data();

              String date = data["date"];

              if (!isToday(date)) {
                return const SizedBox();
              }

              return Card(

                margin: const EdgeInsets.all(10),

                child: ListTile(

                  title: Text(
                    data["name"],
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                          "Vehicle: ${data["vehicleNumber"]}"),

                      Text(
                          "Service: ${data["service"]}"),

                      Text(
                          "Slot: ${data["slot"]}"),

                      Text(
                          "Status: ${data["status"]}"),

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