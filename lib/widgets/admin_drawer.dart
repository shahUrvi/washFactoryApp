import 'package:flutter/material.dart';

import '../screens/admin_requests_screen.dart';
import '../screens/admin_services_screen.dart';
import '../screens/admin_slots_screen.dart';
import '../screens/admin_customers_screen.dart';
import '../screens/login_screen.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {

    return Drawer(

      child: ListView(

        children: [

          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.orange,
            ),
            child: Text(
              "Admin Panel",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
              ),
            ),
          ),

          ListTile(
            title: const Text("Requests"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminRequestsScreen(),
                ),
              );
            },
          ),

          ListTile(
            title: const Text("Services"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminServicesScreen(),
                ),
              );
            },
          ),

          ListTile(
            title: const Text("Slots"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminSlotsScreen(),
                ),
              );
            },
          ),

          ListTile(
            title: const Text("Customers"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminCustomersScreen(),
                ),
              );
            },
          ),

          ListTile(
            title: const Text("Logout"),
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
}