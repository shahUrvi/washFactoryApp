import 'package:flutter/material.dart';

import '../screens/my_profile_screen.dart';
import '../screens/book_service_screen.dart';
import '../screens/ongoing_screen.dart';
import '../screens/history_screen.dart';
import '../screens/about_screen.dart';
import '../screens/contact_screen.dart';
import '../screens/login_screen.dart';
import '../screens/add_vehicle_screen.dart';
import '../utils/session.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [

          /// HEADER WITHOUT PHOTO
          Container(
            color: Colors.orange,
            padding: const EdgeInsets.all(20),
            child: Text(
              "Hi, ${Session.name}",
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          /// My Profile
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("My Profile"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyProfileScreen(),
                ),
              );
            },
          ),

          /// Add Booking
          ListTile(
            leading: const Icon(Icons.add_box),
            title: const Text("Add Booking"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookServiceScreen(),
                ),
              );
            },
          ),

          /// Ongoing
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text("Ongoing Services"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OngoingScreen(),
                ),
              );
            },
          ),

          /// History
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("History"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_car),
            title: const Text("My Vehicles"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddVehicleScreen(),
                ),
              );
            },
          ),
          /// Cancel Booking
          ListTile(
            leading: const Icon(Icons.cancel),
            title: const Text("Cancel Booking"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),

          const Divider(),

          /// About
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("About Us"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),

          /// Contact
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text("Contact Us"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactScreen(),
                ),
              );
            },
          ),

          /// Logout
          /// Logout
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () {

              showDialog(
                context: context,
                builder: (context) {

                  return AlertDialog(

                    title: const Text("Logout"),

                    content: const Text(
                      "Are you sure you want to logout?",
                    ),

                    actions: [

                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text("No"),
                      ),

                      ElevatedButton(
                        onPressed: () {

                          Session.clear();

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                                (route) => false,
                          );

                        },
                        child: const Text("Yes"),
                      ),

                    ],
                  );
                },
              );

            },
          ),

        ],
      ),
    );
  }
}