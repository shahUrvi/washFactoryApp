import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() =>
      _AdminCustomersScreenState();
}

class _AdminCustomersScreenState
    extends State<AdminCustomersScreen> {

  String searchText = "";

  // ================= CALL =================

  Future<void> callCustomer(String phone) async {
    final Uri url = Uri.parse("tel:$phone");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  // ================= FILTER =================

  List filterDocs(List docs) {
    return docs.where((doc) {
      var data = doc.data() as Map<String, dynamic>;

      String name =
          data["name"]?.toString().toLowerCase() ?? "";

      String phone =
          data["phone"]?.toString().toLowerCase() ?? "";

      String vehicleNumber =
          data["vehicleNumber"]?.toString().toLowerCase() ?? "";

      String service =
          data["service"]?.toString().toLowerCase() ?? "";

      // SEARCH (VERY IMPORTANT)
      if (searchText.isNotEmpty) {
        if (!name.contains(searchText) &&
            !phone.contains(searchText) &&
            !vehicleNumber.contains(searchText) &&
            !service.contains(searchText)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Customers"),
        backgroundColor: const Color(0xFF6D4C41),
        elevation: 1,
      ),

      body: Column(
        children: [

          // ===== SEARCH =====

          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search name / phone / car / bike / wash",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText =
                      value.toLowerCase();
                });
              },
            ),
          ),

          // ===== LIST =====

          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("bookings")
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                var docs = snapshot.data!.docs;

                var filteredDocs = filterDocs(docs);

                if (filteredDocs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No Customers Found",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredDocs.length,
                  itemBuilder:
                      (context, index) {

                    var data =
                    filteredDocs[index]
                        .data()
                    as Map<String, dynamic>;

                    String name =
                        data["name"] ?? "No Name";

                    String phone =
                        data["phone"] ?? "No Phone";

                    String vehicleNumber =
                        data["vehicleNumber"] ?? "No Number";

                    String service =
                        data["service"] ?? "No Service";

                    // ===== AUTO DETECT VEHICLE TYPE =====

                    String vehicleType = "Unknown";

                    String serviceLower =
                    service.toLowerCase();

                    if (serviceLower.contains("car")) {
                      vehicleType = "Car";
                    } else if (serviceLower.contains("bike")) {
                      vehicleType = "Bike";
                    }

                    return Card(
                      color: Colors.white,
                      elevation: 3,
                      margin: EdgeInsets.all(10),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(12),
                      ),

                      child: ListTile(

                        leading: CircleAvatar(
                          backgroundColor:
                          Color(0xFFD7CCC8),
                          child: Icon(
                            Icons.person,
                            color:
                            Color(0xFF6D4C41),
                          ),
                        ),

                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        subtitle: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [

                            Text("Phone: $phone"),

                            Text("Number: $vehicleNumber"),

                            Text(
                              "Vehicle: $vehicleType",
                              style: TextStyle(
                                fontWeight:
                                FontWeight.w500,
                                color: Colors.brown,
                              ),
                            ),

                            Text(
                              "Service: $service",
                              style: TextStyle(
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),

                        trailing: IconButton(
                          icon: Icon(
                            Icons.call,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            if (phone != "No Phone") {
                              callCustomer(phone);
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}