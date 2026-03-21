import 'package:flutter/material.dart';

import '../widgets/drawer_menu.dart';
import 'book_service_screen.dart';
import 'history_screen.dart';
import 'add_vehicle_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      drawer: const DrawerMenu(),

      appBar: AppBar(
        title: const Text("Home"),
        backgroundColor: Colors.orange,
      ),

      backgroundColor: const Color(0xFFE0E0E0),

      body: Padding(
        padding: const EdgeInsets.all(10),

        child: Column(

          children: [

            const SizedBox(height: 10),

            const Text(
              "Welcome to Wash Factory",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// BOOK SERVICE

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.local_car_wash,
                  color: Colors.orange,
                ),

                title: const Text("Book Service"),

                trailing:
                const Icon(Icons.arrow_forward),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const BookServiceScreen(),
                    ),
                  );

                },
              ),
            ),

            /// HISTORY

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.history,
                  color: Colors.orange,
                ),

                title:
                const Text("Service History"),

                trailing:
                const Icon(Icons.arrow_forward),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const HistoryScreen(),
                    ),
                  );

                },
              ),
            ),

            /// VEHICLES

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.directions_car,
                  color: Colors.orange,
                ),

                title:
                const Text("My Vehicles"),

                trailing:
                const Icon(Icons.arrow_forward),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const AddVehicleScreen(),
                    ),
                  );

                },
              ),
            ),

          ],

        ),
      ),
    );
  }
}