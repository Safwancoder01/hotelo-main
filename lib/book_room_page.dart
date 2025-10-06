import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'booking_form_page.dart';

class BookRoomPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DashboardPage()),
            );
          },
        ),
        title: Text('Grand Royale Hotel'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: ListView(
        children: [
          roomCard(
            imageUrl: 'assets/images/simple_room.png',
            roomType: 'Simple Room',
            price: '\₹ 300 / per night',
            features: 'Basic amenities',
            facilities: 'Wi-Fi, TV, Mini-fridge',
            guests: 'Sleeps 3 people',
            area: '20 sq.m',
            onBookNow: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingFormPage(
                    roomType: 'Simple Room',
                    price: '\₹ 300 / per night',
                  ),
                ),
              );
            },
          ),
          roomCard(
            imageUrl: 'assets/images/deluxe_room.png',
            roomType: 'Deluxe Room',
            price: '\₹ 500 / per night',
            features: 'Luxurious amenities',
            facilities: 'Wi-Fi, TV, Mini-fridge, Coffee maker',
            guests: 'Sleeps 3 people + 2 children',
            area: '30 sq.m',
            onBookNow: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingFormPage(
                    roomType: 'Deluxe Room',
                    price: '\₹ 500 / per night',
                  ),
                ),
              );
            },
          ),
          roomCard(
            imageUrl: 'assets/images/luxury_room.png',
            roomType: 'Luxury Room',
            price: '\₹ 700 / per night',
            features: 'High-end amenities',
            facilities: 'Wi-Fi, TV, Mini-fridge, Coffee maker, Jacuzzi',
            guests: 'Sleeps 3 people + 2 children',
            area: '40 sq.m',
            onBookNow: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingFormPage(
                    roomType: 'Luxury Room',
                    price: '\₹ 700 / per night',
                  ),
                ),
              );
            },
          ),
          roomCard(
            imageUrl: 'assets/images/supreme_room.png',
            roomType: 'Supreme Room',
            price: '\₹ 900 / per night',
            features: 'Exclusive amenities',
            facilities: 'Wi-Fi, TV, Mini-fridge, Coffee maker, Private pool',
            guests: 'Sleeps 3 people + 2 children',
            area: '50 sq.m',
            onBookNow: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingFormPage(
                    roomType: 'Supreme Room',
                    price: '\₹ 900 / per night',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget roomCard({
    required String imageUrl,
    required String roomType,
    required String price,
    required String features,
    required String facilities,
    required String guests,
    required String area,
    required VoidCallback onBookNow,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              child: Image.asset(
                imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomType,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Features:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    features,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Facilities:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    facilities,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Guests:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    guests,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Area:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    area,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: onBookNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Book Now',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}