import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'confirm_screen.dart';
import '../utils/session.dart';

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {

  bool loading = true;

  List<String> vehicles = [];
  String selectedVehicle = "";

  List<String> slots = [];
  String selectedSlot = "";

  List<Map<String, String>> services = [];
  String selectedService = "";
  String selectedPrice = "";

  String name = "";

  DateTime selectedDate = DateTime.now();

  final notes = TextEditingController();

  String lastMessage = "";

  /// NEW

  final newVehicle = TextEditingController();
  bool addVehicleMode = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    loading = true;

    var userData = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: Session.phone)
        .get();

    if (userData.docs.isNotEmpty) {
      name = userData.docs.first["name"] ?? "";
    }

    /// VEHICLES

    var v = await FirebaseFirestore.instance
        .collection("vehicles")
        .where("phone", isEqualTo: Session.phone)
        .get();

    vehicles.clear();

    for (var d in v.docs) {
      vehicles.add(d["vehicleNumber"].toString());
    }

    if (vehicles.isNotEmpty) {
      selectedVehicle = vehicles.first;
    }

    /// SLOTS

    var s = await FirebaseFirestore.instance
        .collection("slots")
        .where("enabled", isEqualTo: true)
        .get();

    slots.clear();

    for (var d in s.docs) {
      slots.add(d["time"].toString());
    }

    if (slots.isNotEmpty) {
      selectedSlot = slots.first;
    }

    /// SERVICES

    var serv = await FirebaseFirestore.instance
        .collection("services")
        .where("enabled", isEqualTo: true)
        .get();

    services.clear();

    for (var d in serv.docs) {
      services.add({
        "name": d["name"].toString(),
        "price": d["price"].toString(),
      });
    }

    if (services.isNotEmpty) {
      selectedService = services.first["name"]!;
      selectedPrice = services.first["price"]!;
    }

    loading = false;

    setState(() {});
  }

  /// ADD VEHICLE

  Future<void> addVehicle() async {

    if (newVehicle.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection("vehicles")
        .add({

      "phone": Session.phone,
      "vehicleNumber": newVehicle.text,

    });

    newVehicle.clear();

    addVehicleMode = false;

    await loadData();
  }

  Future<void> pickDate() async {

    DateTime now = DateTime.now();

    DateTime? d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 5)),
    );

    if (d != null) {
      setState(() {
        selectedDate = d;
      });
    }
  }

  Future<bool> checkSlotLimit() async {

    var slotData = await FirebaseFirestore.instance
        .collection("slots")
        .where("time", isEqualTo: selectedSlot)
        .get();

    if (slotData.docs.isEmpty) return true;

    int limit = slotData.docs.first["limit"];

    var bookings = await FirebaseFirestore.instance
        .collection("bookings")
        .where("slot", isEqualTo: selectedSlot)
        .where("date", isEqualTo: selectedDate.toString())
        .get();

    if (bookings.docs.length >= limit) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Slot full"),
        ),
      );

      return false;
    }

    return true;
  }

  Future<void> saveBooking() async {

    bool ok = await checkSlotLimit();
    if (!ok) return;

    var shop = await FirebaseFirestore.instance
        .collection("settings")
        .doc("shop")
        .get();

    int open = shop["openHour"];
    int close = shop["closeHour"];

    int now = DateTime.now().hour;

    bool insideHours = now >= open && now < close;

    var old = await FirebaseFirestore.instance
        .collection("bookings")
        .where("phone", isEqualTo: Session.phone)
        .get();

    bool first = old.docs.isEmpty;

    String status = "pending";
    String message = "Admin will confirm shortly";

    if (!insideHours) {
      status = "waiting";
      message =
      "Request received. Booking will be confirmed tomorrow during working hours.";
    }

    lastMessage = message;

    await FirebaseFirestore.instance
        .collection("bookings")
        .add({

      "phone": Session.phone,
      "name": name,

      "vehicleNumber": selectedVehicle,

      "service": selectedService,
      "price": selectedPrice,

      "slot": selectedSlot,

      "date": selectedDate.toString(),

      "notes": notes.text,

      "status": status,
      "message": message,

      "firstBooking": first,

      "time": Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Book Service"),
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SingleChildScrollView(

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(

            children: [

              /// VEHICLE

              if (!addVehicleMode)

                DropdownButtonFormField<String>(
                  value:
                  selectedVehicle.isEmpty
                      ? null
                      : selectedVehicle,
                  items: vehicles.map((v) {
                    return DropdownMenuItem(
                      value: v,
                      child: Text(v),
                    );
                  }).toList(),
                  onChanged: (v) {
                    setState(() {
                      selectedVehicle = v!;
                    });
                  },
                  decoration:
                  const InputDecoration(
                    labelText: "Vehicle",
                  ),
                )

              else

                TextField(
                  controller: newVehicle,
                  decoration:
                  const InputDecoration(
                    labelText:
                    "Enter Vehicle Number",
                  ),
                ),

              const SizedBox(height: 5),

              Row(
                children: [

                  TextButton(
                    onPressed: () {
                      setState(() {
                        addVehicleMode =
                        !addVehicleMode;
                      });
                    },
                    child: Text(
                      addVehicleMode
                          ? "Select Vehicle"
                          : "Add Vehicle",
                    ),
                  ),

                  if (addVehicleMode)

                    ElevatedButton(
                      onPressed: addVehicle,
                      child:
                      const Text("Save"),
                    ),

                ],
              ),

              const SizedBox(height: 10),

              /// SERVICE

              DropdownButtonFormField<String>(
                value:
                selectedService.isEmpty
                    ? null
                    : selectedService,
                items: services.map((s) {
                  return DropdownMenuItem(
                    value: s["name"],
                    child: Text(
                        "${s["name"]} ₹${s["price"]}"),
                  );
                }).toList(),
                onChanged: (v) {
                  selectedService = v!;
                  setState(() {});
                },
                decoration:
                const InputDecoration(
                  labelText: "Service",
                ),
              ),

              const SizedBox(height: 10),

              /// DATE

              ListTile(
                title: Text(
                    "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
                trailing:
                const Icon(Icons.calendar_today),
                onTap: pickDate,
              ),

              const SizedBox(height: 10),

              /// SLOT

              DropdownButtonFormField<String>(
                value:
                selectedSlot.isEmpty
                    ? null
                    : selectedSlot,
                items: slots.map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(s),
                  );
                }).toList(),
                onChanged: (v) {
                  setState(() {
                    selectedSlot = v!;
                  });
                },
                decoration:
                const InputDecoration(
                  labelText: "Slot",
                ),
              ),

              const SizedBox(height: 10),

              /// NOTES

              TextField(
                controller: notes,
                decoration:
                const InputDecoration(
                  labelText: "Notes",
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {

                  await saveBooking();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ConfirmScreen(
                            message:
                            lastMessage,
                          ),
                    ),
                  );

                },
                child:
                const Text("Send Request"),
              )

            ],
          ),
        ),
      ),
    );
  }
}