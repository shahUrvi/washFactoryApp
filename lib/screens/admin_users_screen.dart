import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Users"),
        backgroundColor: const Color(0xFF6D4C41),
        elevation: 1,
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          var docs = snapshot.data!.docs;

          // ===== EMPTY STATE =====

          if (docs.isEmpty) {
            return Center(
              child: Text(
                "No Users Found",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,

            itemBuilder: (context, index) {

              var userDoc = docs[index];
              var user = userDoc.data() as Map<String, dynamic>;

              String phone = user["phone"]?.toString() ?? "No Phone";
              String name = user["name"]?.toString() ?? "No Name";
              bool verified = user["verified"] == true;

              return Card(
                color: Colors.white,
                elevation: 3,
                margin: const EdgeInsets.all(10),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: ListTile(

                  title: Text(
                    phone,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(name),

                  trailing: verified
                      ? const Text(
                    "Verified",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                      : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF6D4C41),
                    ),
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection("users")
                          .doc(userDoc.id)
                          .update({
                        "verified": true,
                      });
                    },
                    child: const Text("Verify"),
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