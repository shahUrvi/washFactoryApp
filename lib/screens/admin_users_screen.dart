import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Users"),
        backgroundColor: Colors.orange,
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

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder: (context, index) {

              var user = docs[index];

              return Card(

                margin: const EdgeInsets.all(10),

                child: ListTile(

                  title: Text(user["phone"]),
                  subtitle: Text(user["name"]),

                  trailing: user["verified"] == true
                      ? const Text(
                    "Verified",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                      : ElevatedButton(

                    onPressed: () {

                      FirebaseFirestore.instance
                          .collection("users")
                          .doc(user.id)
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