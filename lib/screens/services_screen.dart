import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {

  int expandedIndex = -1;

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF4F5F7),

      appBar: AppBar(
        title: const Text("Our Services"),
        backgroundColor: Colors.orange,
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance
            .collection("services")
            .where("enabled", isEqualTo: true)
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
              child: Text("No services available"),
            );
          }

          return ListView.builder(

            padding: const EdgeInsets.all(12),

            itemCount: docs.length,

            itemBuilder: (context, index) {

              var data = docs[index].data();

              String name = data["name"] ?? "";
              String price = data["price"].toString();
              String desc = data["desc"] ?? "";

              return GestureDetector(

                onTap: () {
                  setState(() {
                    expandedIndex =
                    expandedIndex == index ? -1 : index;
                  });
                },

                child: AnimatedContainer(

                  duration: const Duration(milliseconds: 300),

                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        color: Colors.black12,
                      )
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Row(

                        children: [

                          const Icon(
                            Icons.local_car_wash,
                            color: Colors.orange,
                            size: 30,
                          ),

                          const SizedBox(width: 10),

                          Expanded(

                            child: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          Text(
                            "₹$price",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.orange,
                            ),
                          ),

                          const SizedBox(width: 6),

                          Icon(
                            expandedIndex == index
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),

                      // 🔥 EXPANDED DESCRIPTION
                      if (expandedIndex == index && desc.isNotEmpty) ...[
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            desc,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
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