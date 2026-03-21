import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/admin_drawer.dart';

import 'admin_users_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_slots_screen.dart';
import 'admin_services_screen.dart';
import 'admin_today_screen.dart';
import 'package:audioplayers/audioplayers.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final player = AudioPlayer();
  @override
  void initState() {
    super.initState();
    listenBookings();
  }

  void listenBookings() {

    FirebaseFirestore.instance
        .collection("bookings")
        .snapshots()
        .listen((event) async {

      var shop = await FirebaseFirestore.instance
          .collection("settings")
          .doc("shop")
          .get();

      int open = shop["openHour"];
      int close = shop["closeHour"];

      int now = DateTime.now().hour;

      bool inside = now >= open && now < close;

      if (!inside) return;

      for (var doc in event.docs) {

        var data = doc.data();
        if (data["status"] == "pending") {

          await player.play(
            AssetSource("sounds/ring.wav"),
          );{

          if (mounted) {

            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("New Request"),
                content:
                Text("Booking from ${data["name"]}"),
              ),
            );

          }

          break;
        }

      }

    }});

  }

  String todayString() {
    DateTime now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }

  Widget countCard(String title, int count, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget navCard(
      BuildContext context,
      String title,
      IconData icon,
      Widget screen) {
    return Card(
      child: ListTile(
        leading: Icon(icon,
            color: Colors.orange),
        title: Text(title),
        trailing:
        const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => screen),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const AdminDrawer(),

      appBar: AppBar(
        title:
        const Text("Admin Dashboard"),
      ),

      body: SingleChildScrollView(

        child: Padding(
          padding:
          const EdgeInsets.all(12),

          child: Column(

            children: [

              const SizedBox(height: 10),

              StreamBuilder(

                stream: FirebaseFirestore
                    .instance
                    .collection(
                    "bookings")
                    .snapshots(),

                builder:
                    (context, snapshot) {

                  int total = 0;
                  int pending = 0;
                  int completed = 0;
                  int today = 0;

                  if (snapshot.hasData) {

                    var docs =
                        snapshot
                            .data!
                            .docs;

                    total =
                        docs.length;

                    for (var d in docs) {

                      var data =
                      d.data();

                      if (data["status"] ==
                          "pending")
                        pending++;

                      if (data["status"] ==
                          "completed")
                        completed++;

                      if (data["date"]
                          .toString()
                          .contains(
                          todayString())) {
                        today++;
                      }

                    }

                  }

                  return GridView.count(
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    children: [

                      countCard(
                          "Total",
                          total,
                          Icons.list,
                          Colors.blue),

                      countCard(
                          "Pending",
                          pending,
                          Icons.access_time,
                          Colors.orange),

                      countCard(
                          "Today",
                          today,
                          Icons.today,
                          Colors.purple),

                      countCard(
                          "Done",
                          completed,
                          Icons.check,
                          Colors.green),

                    ],
                  );

                },

              ),

              const SizedBox(height: 10),

              navCard(
                  context,
                  "Requests",
                  Icons.list,
                  const AdminRequestsScreen()),

              navCard(
                  context,
                  "Today",
                  Icons.today,
                  const AdminTodayScreen()),

              navCard(
                  context,
                  "Services",
                  Icons.build,
                  const AdminServicesScreen()),

              navCard(
                  context,
                  "Slots",
                  Icons.access_time,
                  const AdminSlotsScreen()),

              navCard(
                  context,
                  "Users",
                  Icons.people,
                  const AdminUsersScreen()),

            ],

          ),

        ),

      ),

    );

  }

}