import 'dart:ui';

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'user_details_screen.dart';

class AdminDashboardPage extends StatefulWidget {
  @override
  _AdminDashboardPageState createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> with TickerProviderStateMixin {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> loggedInUsers = [];
  bool _isLoading = true;
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 1, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 1, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _loadUsers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final loadedUsers = await _databaseHelper.getAllUsers();
      final loggedInUsersList = await _databaseHelper.getLoggedInUsers();
      
      setState(() {
        users = loadedUsers;
        loggedInUsers = loggedInUsersList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading users: $e'),
          backgroundColor: Color(0xFFFF0066),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A0033),
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        backgroundColor: Color(0xFF1A0033),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Color(0xFF8B00FF),
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'All Users'),
            Tab(text: 'Active Sessions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserList(),
          _buildActiveSessions(),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B00FF)),
            ),
            SizedBox(height: 16),
            Text(
              'Loading users...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      color: Color(0xFF8B00FF),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return _buildUserCard(user);
        },
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final isOnline = user[DatabaseHelper.columnIsLoggedIn] == 1;
    final loginCount = user[DatabaseHelper.columnLoginCount] ?? 0;
    final totalSessionTime = user[DatabaseHelper.columnTotalSessionTime] ?? 0;
    final lastLogin = user[DatabaseHelper.columnLastLogin] != null
        ? DateTime.parse(user[DatabaseHelper.columnLastLogin])
        : null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserDetailsScreen(user: user),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D004D),
              Color(0xFF1A0033),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF8B00FF).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0xFF8B00FF).withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
              offset: Offset(-4, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Color(0xFF8B00FF).withOpacity(0.3),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF8B00FF).withOpacity(0.1),
                    Color(0xFF4d008a).withOpacity(0.05),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isOnline ? Color(0xFF00FF00) : Colors.red,
                          boxShadow: [
                            BoxShadow(
                              color: (isOnline ? Color(0xFF00FF00) : Colors.red).withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        isOnline ? 'Online' : 'Offline',
                        style: TextStyle(
                          color: isOnline ? Color(0xFF00FF00) : Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF8B00FF).withOpacity(0.3),
                              Color(0xFF4d008a).withOpacity(0.2),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF8B00FF).withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.person,
                          color: Color(0xFF8B00FF),
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    user[DatabaseHelper.columnName] ?? 'Unknown User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'ID: ${user[DatabaseHelper.columnId]}',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF8B00FF).withOpacity(0.2),
                          Color(0xFF4d008a).withOpacity(0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Color(0xFF8B00FF).withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF8B00FF).withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: _buildStatItem(
                            'Total Logins',
                            loginCount.toString(),
                            Icons.login,
                            Color(0xFF8B00FF),
                          ),
                        ),
                        SizedBox(width: 12),
                        Flexible(
                          child: _buildStatItem(
                            'Session Time',
                            '${(totalSessionTime / 3600).toStringAsFixed(1)}h',
                            Icons.timer,
                            Color(0xFF00FF00),
                          ),
                        ),
                        SizedBox(width: 12),
                        Flexible(
                          child: _buildStatItem(
                            'Last Login',
                            lastLogin != null
                                ? '${lastLogin.day}/${lastLogin.month}/${lastLogin.year}'
                                : 'Never',
                            Icons.calendar_today,
                            Color(0xFFBB86FC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveSessions() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B00FF)),
            ),
            SizedBox(height: 16),
            Text(
              'Loading active sessions...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      color: Color(0xFF8B00FF),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: loggedInUsers.length,
        itemBuilder: (context, index) {
          final user = loggedInUsers[index];
          return _buildSessionCard(user);
        },
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> user) {
    final sessionStart = user[DatabaseHelper.columnSessionStart] != null
        ? DateTime.parse(user[DatabaseHelper.columnSessionStart])
        : null;
    final lastLogin = user[DatabaseHelper.columnLastLogin] != null
        ? DateTime.parse(user[DatabaseHelper.columnLastLogin])
        : null;
    final duration = sessionStart != null
        ? DateTime.now().difference(sessionStart)
        : Duration.zero;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A0033),
            Color(0xFF2D004D),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF8B00FF).withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 1,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(
                color: Color(0xFF8B00FF).withOpacity(0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF00FF00),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF00FF00).withOpacity(0.3),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Active Session',
                      style: TextStyle(
                        color: Color(0xFF00FF00),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xFF8B00FF).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.timer,
                        color: Color(0xFF8B00FF),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  user[DatabaseHelper.columnName] ?? 'Unknown User',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'ID: ${user[DatabaseHelper.columnId]}',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF8B00FF).withOpacity(0.15),
                        Color(0xFF4d008a).withOpacity(0.15),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Color(0xFF8B00FF).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: _buildStatItem(
                          'Session Duration',
                          '${duration.inHours}h ${duration.inMinutes % 60}m',
                          Icons.timer,
                          Color(0xFF00FF00),
                        ),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: _buildStatItem(
                          'Last Login',
                          lastLogin != null
                              ? '${lastLogin.day}/${lastLogin.month}/${lastLogin.year}'
                              : 'Never',
                          Icons.calendar_today,
                          Color(0xFFBB86FC),
                        ),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: _buildStatItem(
                          'Login Time',
                          sessionStart != null
                              ? '${sessionStart.hour}:${sessionStart.minute}'
                              : 'N/A',
                          Icons.access_time,
                          Color(0xFF8B00FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
} 