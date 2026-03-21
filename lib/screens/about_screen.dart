import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            // ================= HEADER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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

                  CircleAvatar(
                    radius: 50,
                    backgroundImage: AssetImage("assets/admin.jpg"),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Wash Factory",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Premium Vehicle Care Service",
                    style: TextStyle(color: Colors.white70),
                  ),

                  SizedBox(height: 10),

                  // FUTURE READY TEXT
                  Text(
                    "Founded by Your Name",
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= DESCRIPTION =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "We provide professional vehicle washing services with top-notch quality, eco-friendly products, and customer satisfaction as our priority.",
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= FEATURES =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [

                  Text(
                    "Our Features",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  ListTile(
                    leading: Icon(Icons.local_car_wash, color: Colors.orange),
                    title: Text("High Quality Service"),
                  ),

                  ListTile(
                    leading: Icon(Icons.eco, color: Colors.green),
                    title: Text("Eco-Friendly Products"),
                  ),

                  ListTile(
                    leading: Icon(Icons.timer, color: Colors.blue),
                    title: Text("Quick Service"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= GALLERY =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Gallery",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    height: 120,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [

                        galleryImage("assets/car1.jpg"),
                        galleryImage("assets/car2.jpg"),
                        galleryImage("assets/car3.jpg"),
                        galleryImage("assets/car4.jpg"),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= CONTACT =================
            const ListTile(
              leading: Icon(Icons.phone, color: Colors.orange),
              title: Text("+91 9876543210"),
            ),

            const ListTile(
              leading: Icon(Icons.email, color: Colors.orange),
              title: Text("washfactory@gmail.com"),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget galleryImage(String path) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      width: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: DecorationImage(
          image: AssetImage(path),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}