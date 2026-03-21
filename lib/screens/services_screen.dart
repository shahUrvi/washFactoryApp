import 'package:flutter/material.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Our Services"),
        backgroundColor: Colors.orange,
      ),

      body: ListView(

        padding: const EdgeInsets.all(10),

        children: const [

          Card(
            child: ListTile(
              title: Text("Basic Wash"),
              subtitle: Text(
                  "Exterior wash, drying, tyre cleaning"),
              trailing: Text("₹200"),
            ),
          ),

          Card(
            child: ListTile(
              title: Text("Premium Wash"),
              subtitle: Text(
                  "Exterior + Interior + Polish"),
              trailing: Text("₹500"),
            ),
          ),

          Card(
            child: ListTile(
              title: Text("Interior Cleaning"),
              subtitle: Text(
                  "Seat cleaning, vacuum, dashboard"),
              trailing: Text("₹300"),
            ),
          ),

        ],
      ),
    );
  }
}