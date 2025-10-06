import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'admin_dashboard_page.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  Map<String, dynamic>? userData;
  bool _isLoading = true;
  
  // Creator details
  final Map<String, String> creatorDetails = {
    'name': 'Safwan Khot',
    'role': 'App Creator & Developer',
    'email': 'safwankhot3@gmail.com',
    'github': 'github.com/Safwancoder01',
    'linkedin': 'linkedin.com/in/Safwan Khot',
    'bio': 'Passionate developer creating innovative solutions with Flutter and modern technologies.',
  };

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final users = await _databaseHelper.getAllUsers();
      if (users.isNotEmpty) {
        setState(() {
          userData = users.first;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Color(0xFF1A0033),
        actions: [
          if (userData != null && userData!['is_admin'] == 1)
            IconButton(
              icon: Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboardPage()),
                );
              },
              tooltip: 'Admin Dashboard',
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Creator Profile Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF1A0033),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(0xFF8B00FF),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          creatorDetails['name']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          creatorDetails['role']!,
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF8B00FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoSection('Bio', creatorDetails['bio']!),
                        SizedBox(height: 20),
                        _buildContactInfo(
                          'Email',
                          creatorDetails['email']!,
                          Icons.email,
                        ),
                        _buildContactInfo(
                          'GitHub',
                          creatorDetails['github']!,
                          Icons.code,
                        ),
                        _buildContactInfo(
                          'LinkedIn',
                          creatorDetails['linkedin']!,
                          Icons.work,
                        ),
                        SizedBox(height: 30),
                        _buildSkillsSection(),
                      ],
                    ),
                  ),
                  // User Profile Section
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Profile',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A0033),
                          ),
                        ),
                        SizedBox(height: 20),
                        _buildInfoCard(
                          title: 'Personal Information',
                          children: [
                            _buildInfoRow('Name', userData?['name'] ?? 'N/A'),
                            _buildInfoRow('Email', userData?['email'] ?? 'N/A'),
                            _buildInfoRow('ID', userData?['id']?.toString() ?? 'N/A'),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildInfoCard(
                          title: 'Account Statistics',
                          children: [
                            _buildInfoRow(
                              'Total Logins',
                              userData?['login_count']?.toString() ?? '0',
                            ),
                            _buildInfoRow(
                              'Last Login',
                              userData?['last_login'] != null
                                  ? DateTime.parse(userData!['last_login'])
                                      .toString()
                                      .split('.')[0]
                                  : 'Never',
                            ),
                            _buildInfoRow(
                              'Total Session Time',
                              '${userData?['total_session_time']?.toStringAsFixed(1) ?? '0'} hours',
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

  Widget _buildInfoSection(String title, String content) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A0033),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B00FF),
            ),
          ),
          SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(String title, String value, IconData icon) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A0033),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Color(0xFF8B00FF),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF8B00FF),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    final List<String> skills = [
      'Flutter',
      'Dart',
      'Mobile Development',
      'UI/UX Design',
      'Firebase',
      'REST APIs',
    ];

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A0033),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skills',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B00FF),
            ),
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map((skill) => _buildSkillChip(skill)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String skill) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(0xFF8B00FF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFF8B00FF).withOpacity(0.3)),
      ),
      child: Text(
        skill,
        style: TextStyle(
          color: Color(0xFF8B00FF),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4d008a),
              ),
            ),
            SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
} 