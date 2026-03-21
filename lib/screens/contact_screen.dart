import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> call() async {
    final Uri uri = Uri.parse("tel:9876543210");
    await launchUrl(uri);
  }

  Future<void> mail() async {
    final Uri uri = Uri.parse("mailto:washfactory@mail.com");
    await launchUrl(uri);
  }

  Future<void> map() async {
    final Uri uri = Uri.parse("https://maps.google.com/?q=Rajkot");
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          // ================= HEADER =================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.deepOrange],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),

            child: Column(
              children: const [

                SizedBox(height: 30),

                Icon(Icons.contact_phone,
                    size: 60, color: Colors.white),

                SizedBox(height: 10),

                Text(
                  "Contact Us",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "We’re here to help you",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================= CONTACT OPTIONS =================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: Column(
                children: [

                  contactCard(
                    icon: Icons.phone,
                    title: "Call Us",
                    subtitle: "9876543210",
                    color: Colors.green,
                    onTap: call,
                  ),

                  contactCard(
                    icon: Icons.email,
                    title: "Email Us",
                    subtitle: "washfactory@mail.com",
                    color: Colors.blue,
                    onTap: mail,
                  ),

                  contactCard(
                    icon: Icons.location_on,
                    title: "Visit Us",
                    subtitle: "Rajkot",
                    color: Colors.red,
                    onTap: map,
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CUSTOM CARD =================
  Widget contactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      child: Material(
        elevation: 5,
        borderRadius: BorderRadius.circular(15),

        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,

          child: Padding(
            padding: const EdgeInsets.all(15),

            child: Row(
              children: [

                // ICON BOX
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),

                const SizedBox(width: 15),

                // TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}