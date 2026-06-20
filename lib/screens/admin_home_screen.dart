import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../widgets/admin_drawer.dart';

import 'admin_users_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_slots_screen.dart';
import 'admin_services_screen.dart';
import 'admin_today_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() =>
      _AdminHomeScreenState();
}

class _AdminHomeScreenState
    extends State<AdminHomeScreen> {

  final player = AudioPlayer();
  bool ringing = false;
  bool firstLoad = true;
  @override
  void initState() {
    super.initState();

    FirebaseMessaging.instance.subscribeToTopic("admin");

    FirebaseMessaging.onMessage.listen((event) {
      print("Notification received");
    });

    listenBookings();
  }

  // ================= LISTEN =================
  void listenBookings() {
    FirebaseFirestore.instance
        .collection("bookings")
        .snapshots()
        .listen((event) async {

      // 🚫 Skip first load (old data)
      if (firstLoad) {
        firstLoad = false;
        return;
      }

      for (var change in event.docChanges) {

        // ✅ Only NEW bookings
        if (change.type != DocumentChangeType.added) continue;

        var data = change.doc.data();

        // ✅ Only pending bookings
        if (data?["status"] != "pending") continue;

        if (ringing) continue;

        ringing = true;

        await player.play(
          AssetSource("sounds/ring.wav"),
        );

        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text("New Booking"),
              content: Text("Request from ${data?["name"]}"),
            ),
          );
        }

        Future.delayed(Duration(seconds: 5), () {
          ringing = false;
        });

        break;
      }
    });
  }
  // ================= DATE FIX =================

  bool isToday(dynamic date) {
    if (date == null) return false;

    DateTime d;

    if (date is Timestamp) {
      d = date.toDate();
    } else {
      d = DateTime.tryParse(date.toString()) ??
          DateTime.now();
    }

    DateTime now = DateTime.now();

    return d.day == now.day &&
        d.month == now.month &&
        d.year == now.year;
  }

  // ================= CLICKABLE CARD =================

  Widget countCard(
      String title,
      int count,
      IconData icon,
      VoidCallback onTap,
      ) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFFEFEBE9),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
            )
          ],
        ),

        padding: EdgeInsets.all(16),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFFD7CCC8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Color(0xFF6D4C41),
              ),
            ),

            SizedBox(height: 8),

            Text(title,
                style: TextStyle(color: Colors.black54)),

            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= NAV CARD =================

  Widget navCard(
      BuildContext context,
      String title,
      IconData icon,
      Widget screen,
      ) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Color(0xFFEFEBE9),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          )
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(0xFFD7CCC8),
          child: Icon(
            icon,
            color: Color(0xFF6D4C41),
          ),
        ),
        title: Text(title),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => screen,
            ),
          );
        },
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      backgroundColor: Color(0xFFF3ECE8),

      appBar: AppBar(
        backgroundColor: Colors.brown,
        elevation: 2,
        title: const Text("Admin Dashboard"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(10),

        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("bookings")
              .snapshots(),

          builder: (context, snapshot) {

            int total = 0;
            int pending = 0;
            int completed = 0;
            int today = 0;

            if (snapshot.hasData) {
              var docs = snapshot.data!.docs;

              total = docs.length;

              for (var d in docs) {
                var data = d.data();

                if (data["status"] == "pending") {
                  pending++;
                }

                if (data["status"] == "completed") {
                  completed++;
                }

                if (isToday(data["date"])) {
                  today++;
                }
              }
            }

            return Column(
              children: [

                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.2,
                  physics:
                  NeverScrollableScrollPhysics(),

                  children: [

                    // TOTAL
                    countCard(
                      "Total",
                      total,
                      Icons.list,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const AdminRequestsScreen(),
                          ),
                        );
                      },
                    ),

                    // PENDING
                    countCard(
                      "Pending",
                      pending,
                      Icons.access_time,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const AdminRequestsScreen(
                              statusFilter: "pending",
                            ),
                          ),
                        );
                      },
                    ),

                    // TODAY
                    countCard(
                      "Today",
                      today,
                      Icons.today,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const AdminTodayScreen(),
                          ),
                        );
                      },
                    ),

                    // DONE
                    countCard(
                      "Done",
                      completed,
                      Icons.check,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const AdminRequestsScreen(
                              statusFilter: "completed",
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                SizedBox(height: 10),

                navCard(context, "Requests", Icons.list,
                    const AdminRequestsScreen()),

                navCard(context, "Today", Icons.today,
                    const AdminTodayScreen()),

                navCard(context, "Services", Icons.build,
                    const AdminServicesScreen()),

                navCard(context, "Slots", Icons.access_time,
                    const AdminSlotsScreen()),

                navCard(context, "Users", Icons.people,
                    const AdminUsersScreen()),
              ],
            );
          },
        ),
      ),
    );
  }
}