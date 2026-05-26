import 'package:flutter/material.dart';
import 'package:flutter_application_1/component/prof.dart';
import 'package:flutter_application_1/helpers/database_helper.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String _name = '';
  String _bio = '';
  int _totalCompleted = 0;
  int _totalTasks = 0;
  int _currentStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final info = await _dbHelper.getProfileInfo();
    final completed = await _dbHelper.getTotalTasksCompleted();
    final total = await _dbHelper.getTotalTasks();
    final streak = await _dbHelper.getCurrentStreak();

    setState(() {
      _name = info['name'] ?? '';
      _bio = info['bio'] ?? '';
      _totalCompleted = completed;
      _totalTasks = total;
      _currentStreak = streak;
    });
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _name);
    final bioController = TextEditingController(text: _bio);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        return AlertDialog(
          title: Text(
            'Edit Profile',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: GoogleFonts.poppins(fontSize: screenWidth * 0.04),
                decoration: InputDecoration(
                  labelText: 'Name',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.orange),
                  ),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: bioController,
                style: GoogleFonts.poppins(fontSize: screenWidth * 0.04),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Bio',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.orange),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Save', style: GoogleFonts.poppins(color: Colors.orange)),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await _dbHelper.saveProfileInfo(
        name: nameController.text.trim(),
        bio: bioController.text.trim(),
      );
      await _loadProfile();
    }

    nameController.dispose();
    bioController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(screenWidth * 0.035),
        children: [
          // Profile image
          Center(child: ProfileImagePicker()),

          SizedBox(height: screenHeight * 0.02),

          // Name
          Center(
            child: Text(
              _name.isEmpty ? 'Tap edit to set name' : _name,
              style: GoogleFonts.poppins(
                fontSize: screenWidth * 0.06,
                fontWeight: FontWeight.w700,
                color: _name.isEmpty ? Colors.grey : Colors.black,
              ),
            ),
          ),

          SizedBox(height: screenHeight * 0.005),

          // Bio
          Center(
            child: Text(
              _bio.isEmpty ? 'Add a bio about your habit journey' : _bio,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: screenWidth * 0.035,
                color: _bio.isEmpty ? Colors.grey : Colors.grey[700],
              ),
            ),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Edit button
          Center(
            child: GestureDetector(
              onTap: _editProfile,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.012,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange, Colors.redAccent],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'Edit Profile',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: screenHeight * 0.035),

          // Stats section
          Text(
            'Your Stats',
            style: GoogleFonts.poppins(
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          SizedBox(
            height: 1,
            child: Container(
              decoration: BoxDecoration(color: Colors.black12),
            ),
          ),
          SizedBox(height: screenHeight * 0.015),

          // Stats cards row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.local_fire_department,
                  value: '$_currentStreak',
                  label: 'Day Streak',
                  color: Colors.orange,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.check_circle,
                  value: '$_totalCompleted',
                  label: 'Completed',
                  color: Colors.green,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.list_alt,
                  value: '$_totalTasks',
                  label: 'Total Tasks',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: screenHeight * 0.02,
        horizontal: screenWidth * 0.02,
      ),
      decoration: BoxDecoration(
        color: Colors.transparent,
        
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: screenWidth * 0.08),
          SizedBox(height: screenHeight * 0.008),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: screenWidth * 0.055,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: screenWidth * 0.03,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
