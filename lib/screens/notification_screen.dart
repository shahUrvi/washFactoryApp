import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/session.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("notifications")
            .where("phone", isEqualTo: Session.phone)
            .orderBy("time", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              var data = docs[index].data();

              return ListTile(
                leading: const Icon(Icons.notifications, color: Colors.orange),
                title: Text(data["title"] ?? ""),
                subtitle: Text(data["message"] ?? ""),
              );
            },
          );
        },
      ),
    );
  }
}