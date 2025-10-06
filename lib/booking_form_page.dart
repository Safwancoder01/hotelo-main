
// lib/booking_form_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class BookingFormPage extends StatefulWidget {
  final String roomType;
  final String price;

  BookingFormPage({required this.roomType, required this.price});

  @override
  _BookingFormPageState createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int? _numberOfDays;
  double? _amount;

  void _calculateAmount() {
    if (_checkInDate != null && _checkOutDate != null) {
      final days = _checkOutDate!.difference(_checkInDate!).inDays;
      setState(() {
        _numberOfDays = days;
        _amount = days * double.parse(widget.price.replaceAll('₹', '').replaceAll(' / per night', '').trim());
      });
    }
    else {
      setState(() {
        _numberOfDays = null;
        _amount = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Check-out date must be after check-in date')),
      );
    }
  }

  Future<void> _bookNow() async {
    if (_nameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _checkInDate != null &&
        _checkOutDate != null &&
        _numberOfDays != null &&
        _amount != null) {
      // Prepare booking data
      Map<String, dynamic> booking = {
        DatabaseHelper.columnRoomType: widget.roomType,
        DatabaseHelper.columnPrice: widget.price,
        DatabaseHelper.columnCheckInDate: _checkInDate!.toIso8601String(),
        DatabaseHelper.columnCheckOutDate: _checkOutDate!.toIso8601String(),
        DatabaseHelper.columnNumberOfDays: _numberOfDays!,
        DatabaseHelper.columnAmount: _amount!,
      };

      // Insert into database
      int result = await DatabaseHelper.instance.insertBooking(
        roomType: widget.roomType,
        price: widget.price,
        checkIn: _checkInDate!,
        checkOut: _checkOutDate!,
        name: _nameController.text,
        email: _emailController.text,
        numberOfDays: _numberOfDays!,
        amount: _amount!.toString(),
      );

      if (result > 0) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booked Successfully!')),
        );
        Navigator.pop(context); // Navigate back to previous page
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please complete the form before booking')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text('Booking Form'),
        backgroundColor: Colors.teal,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 3,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _nameController,
                      label: 'Name',
                      icon: Icons.person,
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email,
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: TextEditingController(text: widget.roomType),
                      label: 'Room',
                      icon: Icons.hotel,
                      readOnly: true,
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: TextEditingController(text: widget.price),
                      label: 'Price per Night',
                      icon: Icons.attach_money,
                      readOnly: true,
                    ),
                    SizedBox(height: 20),
                    _buildDateField(
                      label: 'Check-in Date',
                      date: _checkInDate,
                      onTap: () async {
                        FocusScope.of(context).requestFocus(FocusNode());
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (selectedDate != null) {
                          setState(() {
                            _checkInDate = selectedDate;
                            _checkOutDate = null; // Reset check-out date when new check-in date is selected
                          });
                          _calculateAmount();
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    _buildDateField(
                      label: 'Check-out Date',
                      date: _checkOutDate,
                      onTap: () async {
                        FocusScope.of(context).requestFocus(FocusNode());
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: _checkInDate?.add(Duration(days: 1)) ?? DateTime.now().add(Duration(days: 1)),
                          firstDate: _checkInDate?.add(Duration(days: 1)) ?? DateTime.now().add(Duration(days: 1)),
                          lastDate: DateTime(2101),
                        );
                        if (selectedDate != null) {
                          setState(() {
                            _checkOutDate = selectedDate;
                          });
                          _calculateAmount();
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: TextEditingController(
                        text: _numberOfDays == null ? '' : _numberOfDays.toString(),
                      ),
                      label: 'Number of Days',
                      icon: Icons.calendar_today,
                      readOnly: true,
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: TextEditingController(
                        text: _amount != null ? '₹ ${_amount!.toStringAsFixed(2)}' : '',
                      ),
                      label: 'Amount',
                      icon: Icons.money,
                      readOnly: true,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _bookNow,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Book Now',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.teal),
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required Function() onTap,
  }) {
    return TextFormField(
      controller: TextEditingController(text: date == null ? '' : DateFormat('yyyy-MM-dd').format(date)),
      readOnly: true,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.calendar_today, color: Colors.teal),
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      ),
      onTap: onTap,
    );
  }
}