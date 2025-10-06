//dashboard_screen.dart
// lib/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'book_room_page.dart';
import 'view_reservation_page.dart';
import 'add_review_page.dart';
import 'request_service_page.dart';
import 'database_helper.dart';
import 'widgets/touch_animation.dart';
import 'profile_page.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> reviews = [];
  List<Map<String, dynamic>> services = [];
  Map<String, dynamic> statistics = {
    'totalBookings': 0,
    'activeServices': 0,
    'totalReviews': 0,
    'specialRequests': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      // Load reviews
      final List<Map<String, dynamic>> loadedReviews = await _databaseHelper.getReviews();
      // Load services
      final List<Map<String, dynamic>> loadedServices = await _databaseHelper.getServices();
      // Load statistics
      final int totalBookings = await _databaseHelper.getTotalBookings();
      final int activeServices = await _databaseHelper.getActiveServicesCount();
      final int totalReviews = await _databaseHelper.getTotalReviews();
      final int specialRequests = await _databaseHelper.getSpecialRequestsCount();

      setState(() {
        reviews = loadedReviews;
        services = loadedServices;
        statistics = {
          'totalBookings': totalBookings,
          'activeServices': activeServices,
          'totalReviews': totalReviews,
          'specialRequests': specialRequests,
        };
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      // Show error message to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load dashboard data. Please try again.'),
          backgroundColor: Color(0xFFFF0066),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text('Logout'),
                    content: Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: Text('Logout', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          color: Color(0xFF8B00FF),
          child: ListView(
            padding: EdgeInsets.all(16),
            children: [
              Text(
                'Welcome back, User!',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 24),
              
              // Statistics Cards
              SizedBox(
                height: 180,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildStatCard(
                      context,
                      'Total Bookings',
                      statistics['totalBookings'].toString(),
                      Icons.hotel,
                      Color(0xFF8B00FF),
                    ),
                    SizedBox(width: 16),
                    _buildStatCard(
                      context,
                      'Active Services',
                      statistics['activeServices'].toString(),
                      Icons.room_service,
                      Color(0xFFAA00FF),
                    ),
                    SizedBox(width: 16),
                    _buildStatCard(
                      context,
                      'Reviews',
                      statistics['totalReviews'].toString(),
                      Icons.star,
                      Color(0xFF9F7AEA),
                    ),
                    SizedBox(width: 16),
                    _buildStatCard(
                      context,
                      'Special Requests',
                      statistics['specialRequests'].toString(),
                      Icons.card_giftcard,
                      Color(0xFFBB86FC),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Recent Reviews Section
              _buildSectionTitle(context, 'Recent Reviews'),
              SizedBox(height: 16),
              reviews.isEmpty
                  ? _buildEmptyState('No reviews yet', Icons.rate_review)
                  : Column(
                      children: reviews.map((review) => _buildReviewCard(context, review)).toList(),
                    ),
              
              SizedBox(height: 32),
              
              // Special Services Section
              _buildSectionTitle(context, 'Special Services'),
              SizedBox(height: 16),
              services.isEmpty
                  ? _buildEmptyState('No active services', Icons.room_service)
                  : Column(
                      children: services.map((service) => _buildServiceCard(context, service)).toList(),
                    ),
              
              SizedBox(height: 32),
              
              // Service Statistics Chart
              _buildSectionTitle(context, 'Service Statistics'),
              SizedBox(height: 16),
              Container(
                height: 300,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A0033),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF8B00FF).withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Requests Distribution',
                      style: TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 24),
                    Expanded(
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 10,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              tooltipBgColor: Color(0xFF1A0033),
                              tooltipRoundedRadius: 8,
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  '${rod.toY.toInt()} requests',
                                  TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  String text = '';
                                  switch (value.toInt()) {
                                    case 0:
                                      text = 'Cleaning';
                                      break;
                                    case 1:
                                      text = 'Spa';
                                      break;
                                    case 2:
                                      text = 'Room Service';
                                      break;
                                    case 3:
                                      text = 'Maintenance';
                                      break;
                                    case 4:
                                      text = 'Special';
                                      break;
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      text,
                                      style: TextStyle(
                                        color: Color(0xFFE2E8F0),
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: TextStyle(
                                      color: Color(0xFFE2E8F0),
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: FlGridData(
                            show: true,
                            drawHorizontalLine: true,
                            horizontalInterval: 2,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Color(0xFF8B00FF).withOpacity(0.1),
                                strokeWidth: 1,
                              );
                            },
                          ),
                          barGroups: [
                            _createBarGroup(0, 8, Color(0xFF8B00FF)),
                            _createBarGroup(1, 5, Color(0xFFAA00FF)),
                            _createBarGroup(2, 7, Color(0xFF9F7AEA)),
                            _createBarGroup(3, 4, Color(0xFFBB86FC)),
                            _createBarGroup(4, 3, Color(0xFFD4BBFF)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Quick Actions
              _buildSectionTitle(context, 'Quick Actions'),
              SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.3,
                children: [
                  _buildActionCard(
                    context,
                    'Book a Room',
                    Icons.hotel,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BookRoomPage()),
                    ).then((_) => _loadDashboardData()),
                  ),
                  _buildActionCard(
                    context,
                    'Request Service',
                    Icons.room_service,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RequestServicePage()),
                    ).then((_) => _loadDashboardData()),
                  ),
                  _buildActionCard(
                    context,
                    'View Bookings',
                    Icons.book_online,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ViewReservationPage()),
                    ).then((_) => _loadDashboardData()),
                  ),
                  _buildActionCard(
                    context,
                    'Add Review',
                    Icons.star,
                    () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddReviewPage()),
                      );
                      if (result == true) {
                        // Refresh dashboard data if review was added successfully
                        _loadDashboardData();
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Color(0xFF1A0033),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: Color(0xFF8B00FF).withOpacity(0.5),
          ),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Color(0xFF8B00FF).withOpacity(0.5),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, Map<String, dynamic> review) {
    return TouchAnimation(
      onTap: () {},
      animationType: AnimationType.rotate,
      scale: 0.98,
      duration: Duration(milliseconds: 180),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFF1A0033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  review['name'] ?? 'Anonymous',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Color(0xFFE2E8F0),
                  ),
                ),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < (review['rating'] ?? 0) ? Icons.star : Icons.star_border,
                      color: Color(0xFF8B00FF),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              review['comment'] ?? 'No comment',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 8),
            Text(
              _formatDate(review['date']),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Color(0xFF718096),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Unknown date';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildServiceCard(BuildContext context, Map<String, dynamic> service) {
    Color statusColor;
    final status = (service['status'] ?? '').toString().toLowerCase();
    switch (status) {
      case 'active':
        statusColor = Color(0xFF00FF00);
        break;
      case 'completed':
        statusColor = Color(0xFF8B00FF);
        break;
      case 'pending':
        statusColor = Color(0xFFFFAA00);
        break;
      default:
        statusColor = Color(0xFF718096);
    }

    return TouchAnimation(
      onTap: () {},
      animationType: AnimationType.wave,
      scale: 0.97,
      duration: Duration(milliseconds: 250),
      glowColor: statusColor,
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFF1A0033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF8B00FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getServiceIcon(service['type']),
                color: Color(0xFF8B00FF),
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service['type'] ?? 'Unknown Service',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    service['description'] ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    service['time'] ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Text(
                (service['status'] ?? 'Unknown').toString().toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getServiceIcon(String? serviceType) {
    if (serviceType == null) return Icons.miscellaneous_services;
    
    switch (serviceType.toLowerCase()) {
      case 'room cleaning':
        return Icons.cleaning_services;
      case 'spa treatment':
        return Icons.spa;
      case 'room service':
        return Icons.room_service;
      case 'maintenance':
        return Icons.build;
      case 'laundry':
        return Icons.local_laundry_service;
      default:
        return Icons.miscellaneous_services;
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return TouchAnimation(
      onTap: () {},
      animationType: AnimationType.glow,
      glowColor: color,
      duration: Duration(milliseconds: 200),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFF1A0033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return TouchAnimation(
      onTap: onTap,
      animationType: AnimationType.bounce,
      duration: Duration(milliseconds: 300),
      scale: 0.92,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFF1A0033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Color(0xFF8B00FF), size: 32),
            SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Color(0xFFE2E8F0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _bookingTrendData() {
    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: [
            FlSpot(0, 3),
            FlSpot(1, 4),
            FlSpot(2, 3.5),
            FlSpot(3, 5),
            FlSpot(4, 4),
            FlSpot(5, 6),
            FlSpot(6, 5.5),
          ],
          isCurved: true,
          color: Color(0xFF8B00FF),
          barWidth: 3,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: Color(0xFF8B00FF).withOpacity(0.2),
          ),
        ),
      ],
    );
  }

  PieChartData _feedbackDistributionData() {
    return PieChartData(
      sections: [
        PieChartSectionData(
          value: 40,
          color: Color(0xFF8B00FF),
          title: '5★',
          radius: 50,
          titleStyle: TextStyle(color: Colors.white, fontSize: 12),
        ),
        PieChartSectionData(
          value: 30,
          color: Color(0xFFAA00FF),
          title: '4★',
          radius: 45,
          titleStyle: TextStyle(color: Colors.white, fontSize: 12),
        ),
        PieChartSectionData(
          value: 20,
          color: Color(0xFF9F7AEA),
          title: '3★',
          radius: 40,
          titleStyle: TextStyle(color: Colors.white, fontSize: 12),
        ),
        PieChartSectionData(
          value: 10,
          color: Color(0xFFBB86FC),
          title: '≤2★',
          radius: 35,
          titleStyle: TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }

  BarChartGroupData _createBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: LinearGradient(
            colors: [
              color,
              color.withOpacity(0.5),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          width: 20,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 10,
            color: color.withOpacity(0.1),
          ),
        ),
      ],
    );
  }
}