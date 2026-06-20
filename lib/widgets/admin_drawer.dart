import 'package:flutter/material.dart';

import '../screens/admin_home_screen.dart';
import '../screens/admin_requests_screen.dart';
import '../screens/admin_services_screen.dart';
import '../screens/admin_slots_screen.dart';
import '../screens/admin_customers_screen.dart';
import '../screens/admin_today_screen.dart';
import '../screens/login_screen.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF3E2723), // dark brown
      child: ListView(
        children: [

          /// HEADER
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF5D4037), // brown
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [

                Icon(
                  Icons.admin_panel_settings,
                  color: Colors.orange,
                  size: 40,
                ),

                SizedBox(height: 10),

                Text(
                  "Admin Panel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  "Wash Factory",
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          /// DASHBOARD
          drawerItem(
            context,
            icon: Icons.dashboard,
            title: "Dashboard",
            screen: const AdminHomeScreen(),
          ),

          /// REQUESTS
          drawerItem(
            context,
            icon: Icons.assignment,
            title: "Requests",
            screen: const AdminRequestsScreen(),
          ),

          /// TODAY
          drawerItem(
            context,
            icon: Icons.today,
            title: "Today Bookings",
            screen: const AdminTodayScreen(),
          ),

          /// SERVICES
          drawerItem(
            context,
            icon: Icons.miscellaneous_services,
            title: "Services",
            screen: const AdminServicesScreen(),
          ),

          /// SLOTS
          drawerItem(
            context,
            icon: Icons.schedule,
            title: "Slots",
            screen: const AdminSlotsScreen(),
          ),

          /// CUSTOMERS
          drawerItem(
            context,
            icon: Icons.people,
            title: "Customers",
            screen: const AdminCustomersScreen(),
          ),

          const Divider(color: Colors.white30),

          /// LOGOUT
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.orange),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                    (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  /// reusable item
  Widget drawerItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Widget screen,
      }) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => screen,
          ),
        );
      },
    );
  }
}