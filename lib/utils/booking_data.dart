class Booking {

  String vehicle;
  String service;
  String slot;
  String status;

  Booking({
    required this.vehicle,
    required this.service,
    required this.slot,
    this.status = "Pending",
  });

}

class BookingData {

  static List<Booking> bookings = [];

}