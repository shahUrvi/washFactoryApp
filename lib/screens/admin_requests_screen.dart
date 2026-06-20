import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRequestsScreen extends StatefulWidget {
  final String? statusFilter;

  const AdminRequestsScreen({super.key, this.statusFilter});

  @override
  State<AdminRequestsScreen> createState() =>
      _AdminRequestsScreenState();
}

class _AdminRequestsScreenState
    extends State<AdminRequestsScreen> {

  String selectedFilter = "all";
  String searchText = "";

  @override
  void initState() {
    super.initState();

    if (widget.statusFilter != null) {
      selectedFilter = widget.statusFilter!;
    }
  }

  // ================= FILTER FUNCTION =================

  List filterDocs(List docs) {
    return docs.where((doc) {
      var data = doc.data() as Map<String, dynamic>;

      // STATUS FILTER
      if (selectedFilter != "all" &&
          data["status"] != selectedFilter) {
        return false;
      }

      // SEARCH FILTER
      String name =
          data["name"]?.toString().toLowerCase() ?? "";
      String vehicle =
          data["vehicleNumber"]
              ?.toString()
              .toLowerCase() ?? "";

      if (searchText.isNotEmpty) {
        if (!name.contains(searchText) &&
            !vehicle.contains(searchText)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // ================= UPDATE STATUS =================
  Future<void> updateStatus(String id, String status) async {

    // 🔥 GET BOOKING DATA FIRST
    var doc = await FirebaseFirestore.instance
        .collection("bookings")
        .doc(id)
        .get();

    var data = doc.data() as Map<String, dynamic>;

    String phone = data["phone"] ?? "";

    // 🔥 UPDATE STATUS
    await FirebaseFirestore.instance
        .collection("bookings")
        .doc(id)
        .update({
      "status": status,
    });

    // 🔔 ADD NOTIFICATION
    String title = "";
    String message = "";

    if (status == "approved") {
      title = "Booking Approved";
      message = "Your booking has been approved";
    } else if (status == "completed") {
      title = "Service Completed";
      message = "Your vehicle wash is completed";
    }

    if (title.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection("notifications")
          .add({
        "phone": phone,
        "title": title,
        "message": message,
        "time": Timestamp.now(),
        "read": false,
      });
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Requests"),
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
                hintText: "Search name / vehicle",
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

          // ===== FILTER CHIPS =====

          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [

              filterChip("all"),
              SizedBox(width: 6),
              filterChip("pending"),
              SizedBox(width: 6),

              filterChip("approved"),
              SizedBox(width: 6),

              filterChip("completed"),
            ],
          ),

          SizedBox(height: 10),

          // ===== LIST =====

          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("bookings")
                  .orderBy("time", descending: true)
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

                var filteredDocs =
                filterDocs(docs);

                // EMPTY STATE

                if (filteredDocs.isEmpty) {
                  return Center(
                    child: Text(
                      "No bookings found",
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

                    var doc =
                    filteredDocs[index];

                    var data =
                    doc.data()
                    as Map<String, dynamic>;
                    String status = data["status"] ?? "pending";
                    String before =
                        data["beforeImage"] ?? "";
                    String after =
                        data["afterImage"] ?? "";

                    return Card(
                      color: Colors.white,
                      elevation: 3,
                      margin:
                      EdgeInsets.all(10),

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                            12),
                      ),

                      child: Padding(
                        padding:
                        EdgeInsets.all(12),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              data["name"] ?? "",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 4),

                            Text(
                                "Vehicle: ${data["vehicleNumber"] ?? ""}"),

                            SizedBox(height: 6),

                            Text("Service: ${data["service"] ?? ""}"),
                            Text("Price: ₹${data["price"] ?? ""}"),
                            Text("Slot: ${data["slot"] ?? ""}"),

                            SizedBox(height: 4),

                            Text(
                              "Date: ${data["date"] != null ? DateTime.parse(data["date"]).toString().split(" ")[0] : ""}",
                            ),
                            Text(
                              "Status: ${data["status"] ?? ""}",
                              style: TextStyle(
                                color: Colors.orange,
                              ),
                            ),

                            SizedBox(height: 8),

                            if (before.isNotEmpty)
                              Image.network(
                                  before,
                                  height: 100),

                            if (after.isNotEmpty)
                              Image.network(
                                  after,
                                  height: 100),

                            SizedBox(height: 10),

                            // ===== BUTTONS =====

                            if (status != "completed")
                              Row(
                                children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style:
                                    ElevatedButton
                                        .styleFrom(
                                      backgroundColor:
                                      Color(
                                          0xFF6D4C41),
                                    ),
                        onPressed: status == "pending"
                        ? () async {

                        await updateStatus(doc.id, "approved");

                        setState(() {
                        selectedFilter = "approved"; // ✅ move to approved tab
                        });

                        }
                            : null,
                                    child:
                                    Text("Accept"),
                                  ),
                                ),

                                SizedBox(width: 6),

                                Expanded(
                                  child: ElevatedButton(
                                    style:
                                    ElevatedButton
                                        .styleFrom(
                                      backgroundColor:
                                      Color(
                                          0xFF6D4C41),
                                    ),
                                    onPressed: status == "approved"
                                        ? () async {

                                      await updateStatus(doc.id, "completed");


                                    }
                                        : null,
                                    child:
                                    Text("Done"),
                                  ),
                                ),
                              ],
                            ),
                          ],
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

  // ================= CHIP =================

  Widget filterChip(String label) {
    bool selected = selectedFilter == label;

    return ChoiceChip(
      label: Text(label.toUpperCase()),
      selected: selected,
      selectedColor: Color(0xFF6D4C41),
      labelStyle: TextStyle(
        color:
        selected ? Colors.white : Colors.black,
      ),
      onSelected: (_) {
        setState(() {
          selectedFilter = label;
        });
      },
    );
  }
}