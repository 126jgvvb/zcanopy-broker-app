import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  bool _isLoading = false;
  // Example booking requests (normally from backend API)
   List<Map<String, dynamic>> bookings = [
    {
      "id": "BK2025001",
      "date": "2025-08-21 10:30AM",
      "status": "Pending",
      "observed": false,
      "phone": "+256701234567",
      "houseName": "2-Bedroom Apartment",
      "houseImg": "https://via.placeholder.com/150/0000FF/FFFFFF/?text=House1"
    },
    {
      "id": "BK2025002",
      "date": "2025-08-20 2:15PM",
      "status": "Approved",
      "observed": true,
      "phone": "+256778654321",
      "houseName": "Luxury Villa",
      "houseImg": "https://via.placeholder.com/150/FF0000/FFFFFF/?text=House2"
    },
    {
      "id": "BK2025003",
      "date": "2025-08-19 9:05AM",
      "status": "Rejected",
      "observed": true,
      "phone": "+256756987654",
      "houseName": "Studio Apartment",
      "houseImg": "https://via.placeholder.com/150/00FF00/FFFFFF/?text=House3"
    },
    {
      "id": "BK2025004",
      "date": "2025-08-22 11:00AM",
      "status": "Pending",
      "observed": false,
      "phone": "+256789123456",
      "houseName": "Modern Condo",
      "houseImg": "https://via.placeholder.com/150/FFFF00/000000/?text=House4"
    },
    {
      "id": "BK2025005",
      "date": "2025-08-22 3:45PM",
      "status": "Pending",
      "observed": false,
      "phone": "+256712345678",
      "houseName": "Family Home",
      "houseImg": "https://via.placeholder.com/150/00FFFF/000000/?text=House5"
    },
  ];

  // Function to approve a booking
  void _approveBooking(int index) {
    setState(() {
      bookings[index]["status"] = "Approved";
    });
  }

  Future<void> _getRecenNearBy() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final response = await http
          .get(Uri.parse("https://my-server-url/get-my-bookings/userID=1234"));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data.isNotEmpty) {
          setState(() {
            bookings = data['items'];
          });
        } else {
          print('No nearby properrties were found');
        }
      }
    } catch (e) {
      debugPrint("Error fetching items: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Function to reject a booking
  void _rejectBooking(int index) {
    setState(() {
      bookings[index]["status"] = "Rejected";
    });
  }

  @override
  Widget build(BuildContext context) {
    // Separate bookings into current (approved/rejected) and pending
    final currentBookings =
        bookings.where((booking) => booking["status"] != "Pending").toList();
    final pendingBookings =
        bookings.where((booking) => booking["status"] == "Pending").toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookings", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 169, 97, 14),
      ),
      body: Container(
        child: Container(
          color: Colors.white.withOpacity(0.85),
         /* decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background.jpg'),
              fit: BoxFit.cover,
            ),
          ),*/
          //     color: Colors.white.withOpacity(0.85),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // Current Bookings Section
              if (currentBookings.isNotEmpty) ...[
                const SectionHeader(title: "Current Bookings"),
                ...currentBookings
                    .map((booking) => BookingCard(booking: booking)),
              ],

              // Pending Bookings Section
              if (pendingBookings.isNotEmpty) ...[
                const SectionHeader(title: "New Booking Requests"),
                ...pendingBookings.asMap().entries.map((entry) {
                  final index = bookings.indexOf(entry.value);
                  return PendingBookingCard(
                    booking: entry.value,
                    onApprove: () => _approveBooking(index),
                    onReject: () => _rejectBooking(index),
                  );
                }),
              ],

              // Show message if no bookings
              if (currentBookings.isEmpty && pendingBookings.isEmpty) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(50),
                    child: Text(
                      "No bookings found",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Section Header Widget
class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 169, 97, 14),
        ),
      ),
    );
  }
}

// Booking Card Widget for current bookings
class BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingCard({Key? key, required this.booking}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
     decoration:BoxDecoration(
        color:Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Card(
    //  color: Colors.white.withOpacity(0.85),
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage(booking["houseImg"]),
        ),
        title: Text(
          booking["houseName"],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(" Date: ${booking["date"]}", style: TextStyle(fontSize: 12)),
            Text(" Phone: ${booking["phone"]}", style: TextStyle(fontSize: 12)),
            Text(" Booking ID: ${booking["id"]}",
                style: TextStyle(fontSize: 12)),
            Text(
              "👁 Observed: ${booking["observed"] ? "Seen" : "New"}",
              style: TextStyle(
                color: booking["observed"] ? Colors.grey : Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: booking["status"] == "Approved"
                ? Colors.green.shade100
                : booking["status"] == "Pending"
                    ? Colors.orange.shade100
                    : Colors.red.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            booking["status"],
            style: TextStyle(
              color: booking["status"] == "Approved"
                  ? Colors.green
                  : booking["status"] == "Pending"
                      ? Colors.orange
                      : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: () {
          // Mark as seen when tapped
        },
      ),
    )
    ) ;
  }
}

// Pending Booking Card Widget with approve/reject buttons
class PendingBookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const PendingBookingCard({
    Key? key,
    required this.booking,
    required this.onApprove,
    required this.onReject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return  Container(
        decoration:BoxDecoration(
        color: Colors.white30,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child:Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(booking["houseImg"]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking["houseName"],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(" Date: ${booking["date"]}",
                          style: TextStyle(fontSize: 12)),
                      Text(" Phone: ${booking["phone"]}",
                          style: TextStyle(fontSize: 12)),
                      Text(" Booking ID: ${booking["id"]}",
                          style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 2), //6
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "Pending",
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(
                  width: 150,
                  height: 30,
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "Approve",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 30,
                  child: ElevatedButton(
                    onPressed: onReject,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "Reject",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      
      
     
    );
  }
}
