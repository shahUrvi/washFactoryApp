import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_screen.dart';
import '../widgets/drawer_menu.dart';
import 'book_service_screen.dart';
import 'history_screen.dart';
import 'add_vehicle_screen.dart';
import 'services_screen.dart';
import 'ongoing_screen.dart';
import 'my_profile_screen.dart';

import '../utils/session.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void getToken() async {
  String? token = await FirebaseMessaging.instance.getToken();
  print("FCM TOKEN: $token");

  // ✅ Save in Firestore (IMPORTANT)
  await FirebaseFirestore.instance
      .collection("users")
      .doc(Session.phone)
      .set({
    "token": token,
  }, SetOptions(merge: true));
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}
void requestPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
}

class _HomeScreenState extends State<HomeScreen> {
  bool isDialogShowing = false;
  bool loading = true;

  String notice = "";
  bool noticeEnabled = false;

  String offer = "";
  bool offerEnabled = false;


  int bannerIndex = 0;

  final banners = [
    "assets/banner/banner1.jpg",
    "assets/banner/banner2.jpg",
    "assets/banner/banner3.jpg",
  ];

  @override
  void initState() {
    super.initState();
    loadData();
    getToken();
    requestPermission();
    listenLiveNotifications();
    setupFCM();
  }
  void setupFCM() {

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      print("MESSAGE RECEIVED: ${message.notification?.title}");

      if (message.notification != null) {

        if (!mounted) return;

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(message.notification!.title ?? ""),
            content: Text(message.notification!.body ?? ""),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    });
  }

  Future<void> loadData() async {

    var settings =
    FirebaseFirestore.instance
        .collection("settings");

    var n =
    await settings.doc("notice").get();

    if (n.exists) {
      noticeEnabled =
          n["enabled"] ?? false;
      notice =
          n["text"] ?? "";
    }

    var o =
    await settings.doc("offer").get();

    if (o.exists) {
      offerEnabled =
          o["enabled"] ?? false;
      offer =
          o["text"] ?? "";
    }


    loading = false;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const DrawerMenu(),

      appBar: AppBar(
        title: const Text(
          "Wash Factory",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF97316),

        actions: [

          StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("notifications")
                .where("phone", isEqualTo: Session.phone)
                //.where("read", isEqualTo: false)
                .snapshots(),

            builder: (context, snapshot) {

              int count = snapshot.hasData
                  ? snapshot.data!.docs.length
                  : 0;

              return Stack(
                children: [

                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),

                  if (count > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "$count",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),

      backgroundColor:
      const Color(0xFFF3F4F6),

      body: loading
          ? const Center(
        child:
        CircularProgressIndicator(),
      )
          : SingleChildScrollView(

        child: Column(

          children: [

            header(),
            const SizedBox(height: 40),

            bannerSlider(),
            dotsIndicator(),



            const SizedBox(height: 8),
            Padding(
              padding:
              const EdgeInsets.all(12),

              child: Column(

                children: [

                  if (noticeEnabled)
                    banner(
                        notice,
                        Colors.orange),

                  if (offerEnabled)
                    banner(
                        offer,
                        Colors.green),

                  StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection("bookings")
                        .where("phone", isEqualTo: Session.phone)
                        .orderBy("time", descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {

                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      var docs = snapshot.data!.docs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;

                        return data["status"] == "pending" ||
                            data["status"] == "approved";
                      }).toList();
                      if (docs.isEmpty) return const SizedBox();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            "Ongoing Services (${docs.length})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          ...docs.map((doc) =>
                              bookingCard(doc.data() as Map<String, dynamic>)),
                        ],
                      );
                    },
                  ),
                  const SizedBox(
                      height: 10),

                  quickGrid(),

                  const SizedBox(height: 12),

                  popularServices(),
                  const SizedBox(height: 40),// ✅ correct place
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
  Widget header() {
    return Stack(
      clipBehavior: Clip.none,
      children: [

        Container(
          height: 95,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFF8A00),
                Color(0xFFFFC46B),
              ],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(35),
              bottomRight: Radius.circular(35),
            ),
          ),
        ),

        Positioned(
          left: 16,
          right: 16,
          bottom: -30,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 15,
                  color: Colors.black12,
                )
              ],
            ),
            child: Row(
              children: [

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE0B2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.orange,
                  ),
                ),

                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Hello ${Session.name}",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      "Welcome to Wash Factory 👋",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= SLIDER =================
  Widget bannerSlider() {
    return SizedBox(
      height: 170,
      child: PageView.builder(
        itemCount: banners.length,
        onPageChanged: (i) {
          bannerIndex = i;
          setState(() {});
        },
        itemBuilder: (_, i) {
          return Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 8,
                  color: Colors.black12,
                )
              ],
              image: DecorationImage(
                image: AssetImage(
                    banners[i]),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= BANNER =================

  Widget banner(
      String text,
      Color color,
      ) {

    return Container(

      margin:
      const EdgeInsets.only(
          bottom: 10),

      padding:
      const EdgeInsets.all(12),

      decoration:
      BoxDecoration(
        color:
        color.withOpacity(
            0.2),
        borderRadius:
        BorderRadius
            .circular(12),
      ),

      child: Row(
        children: [

          const Icon(
            Icons.campaign,
            color:
            Colors.orange,
          ),

          const SizedBox(
              width: 8),

          Expanded(
            child:
            Text(text),
          ),
        ],
      ),
    );
  }
  Widget dotsIndicator() {

    return Row(
      mainAxisAlignment:
      MainAxisAlignment.center,

      children:
      List.generate(
        banners.length,
            (i) {

          return Container(
            margin:
            const EdgeInsets.all(4),

            width: bannerIndex == i
                ? 12
                : 6,

            height: 6,

            decoration:
            BoxDecoration(
              color:
              bannerIndex == i
                  ? Colors.orange
                  : Colors.grey,
              borderRadius:
              BorderRadius.circular(
                  10),
            ),
          );
        },
      ),
    );
  }
  Widget statsCard() {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [

          statItem("Bookings", "12"),
          statItem("Vehicles", "3"),
          statItem("Points", "120"),

        ],
      ),
    );
  }

  Widget statItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        Text(title),
      ],
    );
  }
  // ================= BOOKING =================
  Widget bookingCard(Map<String, dynamic> booking){
    String status = booking["status"] ?? "";
    String vehicle = booking["vehicleNumber"] ?? "";
    String service = booking["service"] ?? "";
    var price = booking["price"] ?? "";
    String before = booking["beforeImage"] ?? "";
    String after = booking["afterImage"] ?? "";

    return Card(
      elevation: 4,
      shadowColor: Colors.black26,

      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(12),
      ),

      child: Padding(

        padding:
        const EdgeInsets.all(12),

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            const Text(
              "Current Booking",
              style: TextStyle(
                fontWeight:
                FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 6),

            Text("Vehicle: $vehicle"),

            Text("Service: $service"),

            Text("Price: ₹$price"),
            Text("Slot: ${booking["slot"] ?? ""}"),

            Text(
              "Date: ${booking["date"] != null
                  ? DateTime.parse(booking["date"]).toString().split(" ")[0]
                  : ""}",
            ),

            const SizedBox(height: 8),

            statusTimeline(status),

            const SizedBox(height: 8),

            if (before.isNotEmpty ||
                after.isNotEmpty)

              Row(
                children: [

                  if (before.isNotEmpty)
                    Expanded(
                      child: Column(
                        children: [
                          const Text("Before"),
                          Image.network(
                            before,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),

                  if (after.isNotEmpty)
                    Expanded(
                      child: Column(
                        children: [
                          const Text("After"),
                          Image.network(
                            after,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  // ================= GRID =================

  Widget quickGrid() {

    return GridView.count(

      shrinkWrap: true,

      physics:
      const NeverScrollableScrollPhysics(),

      crossAxisCount: 3,

      childAspectRatio: 1,

      children: [

        item(Icons.local_car_wash,
            "Book",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const BookServiceScreen(),
                ),
              );
            }),

        item(Icons.history,
            "History",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const HistoryScreen(),
                ),
              );
            }),

        item(Icons.directions_car,
            "Vehicles",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const AddVehicleScreen(),
                ),
              );
            }),

        item(Icons.miscellaneous_services,
            "Services",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const ServicesScreen(),
                ),
              );
            }),

        item(Icons.build,
            "Ongoing",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const OngoingScreen(),
                ),
              );
            }),

        item(Icons.person,
            "Profile",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const MyProfileScreen(),
                ),
              );
            }),

      ],
    );
  }
  Widget item(
      IconData icon,
      String text,
      VoidCallback tap,
      ) {
    return GestureDetector(
      onTap: tap,
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black12,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [

            Container(
              padding:
              const EdgeInsets.all(12),
              decoration:
              const BoxDecoration(
                color:
                Color(0xFFFFE0B2),
                shape:
                BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.orange,
                size: 26,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              text,
              style: const TextStyle(
                fontWeight:
                FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void listenLiveNotifications() {

    FirebaseFirestore.instance
        .collection("notifications")
        .where("phone", isEqualTo: Session.phone)
        .where("read", isEqualTo: false)
        .snapshots()
        .listen((snapshot) {

      if (snapshot.docs.isNotEmpty && !isDialogShowing) {

        var doc = snapshot.docs.first;
        var data = doc.data();

        isDialogShowing = true;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              title: const Text("New Notification"),
              content: Text(data["message"] ?? ""),
              actions: [
                TextButton(
                  onPressed: () async {

                    await FirebaseFirestore.instance
                        .collection("notifications")
                        .doc(doc.id)
                        .update({"read": true});   // ✅ ADD THIS

                    Navigator.pop(context);

                    isDialogShowing = false;
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      }
    });
  }
  Widget statusTimeline(String status) {

    List steps = ["pending", "approved", "completed"];

    int index = steps.indexOf(status);
    if (index < 0) index = 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(steps.length, (i) {

        bool done = i <= index;

        return Expanded(
          child: Column(
            children: [

              Row(
                children: [

                  // LEFT LINE
                  if (i != 0)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: done ? Colors.orange : Colors.grey,
                      ),
                    ),

                  // CIRCLE
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? Colors.orange : Colors.grey[300],
                    ),
                    child: Center(
                      child: Icon(
                        done ? Icons.check : Icons.circle,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // RIGHT LINE
                  if (i != steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i < index ? Colors.orange : Colors.grey,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 4),

              Text(
                steps[i],
                style: TextStyle(
                  fontSize: 10,
                  color: done ? Colors.orange : Colors.grey,
                  fontWeight: done ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
  Widget popularServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Popular Services",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 8),

        Row(
          children: [

            serviceCard("Basic Wash"),
            serviceCard("Foam Wash"),
            serviceCard("Premium"),

          ],
        ),
      ],
    );
  }
  Widget serviceCard(String name) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ServicesScreen(),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                blurRadius: 6,
                color: Colors.black12,
              )
            ],
          ),
          child: Column(
            children: [

              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE0B2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_car_wash,
                  color: Colors.orange,
                  size: 20,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}