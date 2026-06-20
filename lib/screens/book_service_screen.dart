import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'confirm_screen.dart';
import '../utils/session.dart';

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});

  @override
  State<BookServiceScreen> createState() =>
      _BookServiceScreenState();
}

class _BookServiceScreenState
    extends State<BookServiceScreen> {

  bool loading = true;
  int step = 0;

  // ================= VEHICLES =================

  List<String> vehicles = [];
  String selectedVehicle = "";

  bool addVehicleMode = false;

  final newVehicle = TextEditingController();

  String selectedCategory = "2W";
  String selectedModel = "";

  List<String> models = [];

  // ================= SERVICES =================

  List<Map<String, String>> services = [];
  String selectedService = "";
  String selectedPrice = "";

  // ================= SLOT =================

  List<String> slots = [];
  String selectedSlot = "";

  DateTime selectedDate = DateTime.now();

  final notes = TextEditingController();

  String name = "";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ================= LOAD =================

  Future<void> loadData() async {

    loading = true;

    // USER

    var userData = await FirebaseFirestore.instance
        .collection("users")
        .where("phone", isEqualTo: Session.phone)
        .get();

    if (userData.docs.isNotEmpty) {
      name = userData.docs.first["name"];
    }

    // VEHICLES

    var v = await FirebaseFirestore.instance
        .collection("vehicles")
        .where("phone", isEqualTo: Session.phone)
        .get();

    vehicles.clear();

    for (var d in v.docs) {
      vehicles.add(d["vehicleNumber"]);
    }

    if (vehicles.isNotEmpty) {
      selectedVehicle = vehicles.first;
    }

    // SLOTS

    var s = await FirebaseFirestore.instance
        .collection("slots")
        .where("enabled", isEqualTo: true)
        .get();

    slots.clear();

    for (var d in s.docs) {
      slots.add(d["time"]);
    }

    if (slots.isNotEmpty) {
      selectedSlot = slots.first;
    }

    // SERVICES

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

  // ================= LOAD MODELS =================

  Future<void> loadModels() async {

    var data = await FirebaseFirestore.instance
        .collection("vehicle_models")
        .where("category",
        isEqualTo: selectedCategory)
        .get();

    models.clear();

    for (var d in data.docs) {
      models.add(d["model"]);
    }

    if (models.isNotEmpty) {
      selectedModel = models.first;
    }

    setState(() {});
  }

  // ================= ADD VEHICLE =================

  Future<void> addVehicle() async {

    if (newVehicle.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection("vehicles")
        .add({

      "phone": Session.phone,
      "category": selectedCategory,
      "model": selectedModel,
      "vehicleNumber": newVehicle.text,

    });

    newVehicle.clear();

    addVehicleMode = false;

    await loadData();
  }

  // ================= DATE =================

  Future<void> pickDate() async {

    DateTime now = DateTime.now();

    DateTime? d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate:
      now.add(const Duration(days: 5)),
    );

    if (d != null) {
      selectedDate = d;
      setState(() {});
    }
  }

  // ================= SLOT LIMIT =================
  Future<bool> checkSlotLimit() async {

    var slotData = await FirebaseFirestore
        .instance
        .collection("slots")
        .where("time", isEqualTo: selectedSlot)
        .get();

    if (slotData.docs.isEmpty) {
      return true;
    }

    var limitData = slotData.docs.first.data();

    int limit = 0;

    if (limitData.containsKey("limit") && limitData["limit"] != null) {
      limit = limitData["limit"];
    } else {
      limit = 10; // default fallback
    }
    var bookings = await FirebaseFirestore
        .instance
        .collection("bookings")
        .where("slot", isEqualTo: selectedSlot)
        .where(
      "date",
      isEqualTo: selectedDate.toIso8601String(),
    )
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
  Future<bool> saveBooking() async {

    if (selectedVehicle.isEmpty ||
        selectedService.isEmpty ||
        selectedSlot.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete all steps")),
      );

      return false;
    }

    bool ok = await checkSlotLimit();
    if (!ok) return false;

    String vehicleType = "Unknown";

    var vehicleData = await FirebaseFirestore.instance
        .collection("vehicles")
        .where("vehicleNumber", isEqualTo: selectedVehicle)
        .limit(1)
        .get();

    if (vehicleData.docs.isNotEmpty &&
        vehicleData.docs.first.data().containsKey("category")) {
      vehicleType = vehicleData.docs.first["category"];
    }
    await FirebaseFirestore.instance
        .collection("bookings")
        .add({

      "phone": Session.phone,
      "name": name,
      "vehicleNumber": selectedVehicle,
      "vehicleType": vehicleType,
      "service": selectedService,
      "price": selectedPrice,
      "slot": selectedSlot,
      "date": selectedDate.toIso8601String(),
      "notes": notes.text,
      "status": "pending",
      "message": "Admin will confirm",
      "time": Timestamp.now(),

      "beforeImage": "",
      "afterImage": "",
      "rating": 0,
      "review": "",
    });

    return true; // ✅ THIS LINE FIXES YOUR ERROR
  }

  // ================= STEP UI =================

  Widget stepCircle(String text, int index) {

    bool active = step >= index;

    return Column(
      children: [

        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? Colors.orange
                : Colors.grey,
          ),
          child: Center(
            child: Text(
              text,
              style:
              const TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 4),

        Text(
          text == "1"
              ? "Vehicle"
              : text == "2"
              ? "Service"
              : "Slot",
          style: TextStyle(
            fontSize: 12,
            color: active
                ? Colors.orange
                : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget stepHeader() {

    return Row(
      mainAxisAlignment:
      MainAxisAlignment.spaceEvenly,
      children: [

        stepCircle("1", 0),
        stepCircle("2", 1),
        stepCircle("3", 2),

      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF97316),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Book Service",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Column(
          children: [

            // STEP HEADER
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 12),
              color: const Color(0xFFF97316),
              child: stepHeader(),
            ),

            // MAIN CARD
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        color: Colors.black12,
                      )
                    ],
                  ),
                  child: step == 0
                      ? vehicleStep()
                      : step == 1
                      ? serviceStep()
                      : slotStep(),
                ),
              ),
            ),

            // BUTTON BAR
            buttonBar(),
          ],
        ),
      ),
    );
  }

  // ================= VEHICLE STEP =================

  Widget vehicleStep() {

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        const Text(
          "Select Vehicle",
          style: TextStyle(
            fontSize: 16,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        ...vehicles.map((v) {

          return Card(
            child:
            RadioListTile<String>(
              value: v,
              groupValue:
              selectedVehicle,
              onChanged: (val) {

                selectedVehicle =
                val!;

                setState(() {});
              },
              title: Text(v),
            ),
          );

        }).toList(),

        const SizedBox(height: 10),

        if (!addVehicleMode)

          TextButton.icon(
            onPressed: () async {

              addVehicleMode =
              true;

              await loadModels();

              setState(() {});
            },
            icon:
            const Icon(Icons.add),
            label:
            const Text(
                "Add Vehicle"),
          ),

        if (addVehicleMode)

          Column(
            children: [

              DropdownButtonFormField(
                value:
                selectedCategory,
                items: const [
                  DropdownMenuItem(
                    value: "2W",
                    child:
                    Text(
                        "2 Wheeler"),
                  ),
                  DropdownMenuItem(
                    value: "Car",
                    child:
                    Text("Car"),
                  ),
                ],
                onChanged: (v)
                async {

                  selectedCategory =
                  v!;

                  await loadModels();
                },
                decoration:
                const InputDecoration(
                  labelText:
                  "Category",
                ),
              ),

              const SizedBox(
                  height: 8),

              DropdownButtonFormField(
                value:
                selectedModel,
                items: models
                    .map((m) =>
                    DropdownMenuItem(
                      value: m,
                      child:
                      Text(m),
                    ))
                    .toList(),
                onChanged: (v) {
                  selectedModel =
                  v!;
                },
                decoration:
                const InputDecoration(
                  labelText:
                  "Model",
                ),
              ),

              const SizedBox(
                  height: 8),

              TextField(
                controller:
                newVehicle,
                decoration:
                const InputDecoration(
                  labelText:
                  "Number",
                ),
              ),

              const SizedBox(
                  height: 8),

              Row(
                children: [

                  ElevatedButton(
                    onPressed:
                    addVehicle,
                    child:
                    const Text(
                        "Save"),
                  ),

                  const SizedBox(
                      width: 10),

                  TextButton(
                    onPressed: () {

                      addVehicleMode =
                      false;

                      setState(
                              () {});
                    },
                    child:
                    const Text(
                        "Cancel"),
                  ),

                ],
              ),
            ],
          ),
      ],
    );
  }

  // ================= SERVICE =================

  Widget serviceStep() {

    return DropdownButtonFormField(
      value: selectedService,
      items: services
          .map((s) =>
          DropdownMenuItem(
            value: s["name"],
            child: Text(
                "${s["name"]} ₹${s["price"]}"),
          ))
          .toList(),
      onChanged: (v) {
        selectedService = v!;
        setState(() {});
      },
      decoration:
      const InputDecoration(
        labelText: "Service",
      ),
    );
  }

  // ================= SLOT =================

  Widget slotStep() {

    return Column(
      children: [

        ListTile(
          title: Text(
              selectedDate
                  .toString()
                  .split(" ")
                  .first),
          trailing:
          const Icon(
              Icons.calendar_today),
          onTap: pickDate,
        ),

        DropdownButtonFormField(
          value: selectedSlot,
          items: slots
              .map((s) =>
              DropdownMenuItem(
                value: s,
                child: Text(s),
              ))
              .toList(),
          onChanged: (v) {
            selectedSlot = v!;
            setState(() {});
          },
          decoration:
          const InputDecoration(
            labelText: "Slot",
          ),
        ),

        TextField(
          controller: notes,
          decoration:
          const InputDecoration(
            labelText: "Notes",
          ),
        ),
      ],
    );
  }

  // ================= BUTTON =================

  Widget buttonBar() {

    return Padding(
      padding:
      const EdgeInsets.all(12),

      child: Row(
        children: [

          if (step > 0)

            Expanded(
              child:
              ElevatedButton(
                onPressed: () {

                  step--;

                  setState(() {});
                },
                child:
                const Text(
                    "Back"),
              ),
            ),

          if (step > 0)
            const SizedBox(
                width: 10),

          Expanded(
            child:
            ElevatedButton(

              onPressed:
                  () async {

                if (step < 2) {

                  step++;

                  setState(() {});

                } else {
                  bool success = await saveBooking();

                  if (success) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConfirmScreen(message: ""),
                      ),
                    );
                  }
                }
              },

              child: Text(
                  step < 2
                      ? "Next"
                      : "Confirm"),
            ),
          ),

        ],
      ),
    );
  }
}