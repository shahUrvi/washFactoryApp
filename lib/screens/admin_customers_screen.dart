import 'package:flutter/material.dart';

class AdminCustomersScreen extends StatelessWidget {
  const AdminCustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Customers"),
        backgroundColor: Colors.orange,
      ),

      body: ListView(

        children: const [

          ListTile(
            title: Text("User 1"),
            subtitle: Text("Car"),
          ),

          ListTile(
            title: Text("User 2"),
            subtitle: Text("Bike"),
          ),

        ],
      ),
    );
  }
}