//view_reservation_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class ViewReservationPage extends StatefulWidget {
  @override
  _ViewReservationPageState createState() => _ViewReservationPageState();
}

class _ViewReservationPageState extends State<ViewReservationPage> {
  late Future<List<Map<String, dynamic>>> _bookings;

  @override
  void initState() {
    super.initState();
    _bookings = _fetchBookings();
  }

  // Fetch bookings from the database
  Future<List<Map<String, dynamic>>> _fetchBookings() async {
    return await DatabaseHelper.instance.getAllBookings();
  }

  // Format date to dd-MM-yyyy
  String _formatDate(String dateString) {
    try {
      DateTime dateTime = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200], // Light background for contrast
      appBar: AppBar(
        title: Text(
          'View Reservations',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        backgroundColor: Colors.teal[600],
        elevation: 3,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bookings,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading reservations', style: TextStyle(color: Colors.redAccent)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No bookings available',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
            );
          }

          // List of bookings
          List<Map<String, dynamic>> bookings = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              var booking = bookings[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[800]!, width: 1.5), // Dark border, no shadow
                ),
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(Icons.person, 'Name', booking[DatabaseHelper.columnName]),
                      _buildInfoRow(Icons.email, 'Email', booking[DatabaseHelper.columnEmail]),
                      _buildInfoRow(Icons.hotel, 'Room Type', booking[DatabaseHelper.columnRoomType]),
                      _buildInfoRow(Icons.monetization_on, 'Price', '₹ ${booking[DatabaseHelper.columnPrice]}'),
                      _buildInfoRow(Icons.calendar_today, 'Check-in', _formatDate(booking[DatabaseHelper.columnCheckInDate])),
                      _buildInfoRow(Icons.calendar_today, 'Check-out', _formatDate(booking[DatabaseHelper.columnCheckOutDate])),
                      _buildInfoRow(Icons.timer, 'Days', '${booking[DatabaseHelper.columnNumberOfDays]}'),
                      _buildInfoRow(Icons.attach_money, 'Total', '₹ ${booking[DatabaseHelper.columnAmount]}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal[700], size: 20), // Icon styling
          SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.teal[800]),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: Colors.grey[900]), // Darker text for contrast
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}