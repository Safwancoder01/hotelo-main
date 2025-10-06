//request_service_page.dart
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'database_helper.dart';

class RequestServicePage extends StatefulWidget {
  @override
  _RequestServicePageState createState() => _RequestServicePageState();
}

class _RequestServicePageState extends State<RequestServicePage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _selectedServiceType = 'Room Cleaning';
  String _selectedTime = '10:00 AM';

  final List<String> _serviceTypes = [
    'Room Cleaning',
    'Spa Treatment',
    'Room Service',
    'Maintenance',
    'Laundry',
    'Special Request'
  ];

  final List<String> _timeSlots = [
    '8:00 AM',
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '1:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
    '5:00 PM',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitService() async {
    if (_formKey.currentState!.validate()) {
      try {
        final result = await DatabaseHelper.instance.insertService(
          service: _selectedServiceType,
          status: 'pending',
          time: _selectedTime,
          description: _descriptionController.text,
        );

        if (result != -1) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Service request submitted successfully!'),
              backgroundColor: Color(0xFF8B00FF),
            ),
          );
          Navigator.pop(context, true);
        } else {
          throw Exception('Failed to submit service request');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit service request. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request Service'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0033),
              Color(0xFF0A0015),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Service Type',
                  style: TextStyle(
                    color: Color(0xFF8B00FF),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color(0xFF8B00FF).withOpacity(0.3),
                    ),
                    color: Color(0xFF1A0033),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedServiceType,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    dropdownColor: Color(0xFF1A0033),
                    items: _serviceTypes.map((String type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(
                          type,
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedServiceType = newValue;
                        });
                      }
                    },
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Preferred Time',
                  style: TextStyle(
                    color: Color(0xFF8B00FF),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color(0xFF8B00FF).withOpacity(0.3),
                    ),
                    color: Color(0xFF1A0033),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedTime,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    dropdownColor: Color(0xFF1A0033),
                    items: _timeSlots.map((String time) {
                      return DropdownMenuItem(
                        value: time,
                        child: Text(
                          time,
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedTime = newValue;
                        });
                      }
                    },
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Service Description',
                  style: TextStyle(
                    color: Color(0xFF8B00FF),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    hintText: 'Please describe your service request...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF8B00FF).withOpacity(0.3),
                      ),
                    ),
                    filled: true,
                    fillColor: Color(0xFF1A0033),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF8B00FF).withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF8B00FF),
                      ),
                    ),
                  ),
                  style: TextStyle(color: Colors.white),
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF8B00FF),
                        Color(0xFFAA00FF),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF8B00FF).withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _submitService,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Submit Request',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}