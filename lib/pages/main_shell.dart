import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/helpers/database_helper.dart';
import 'package:flutter_application_1/pages/home.dart';
import 'package:flutter_application_1/pages/add.dart';
import 'package:flutter_application_1/pages/profile.dart';
import 'package:google_fonts/google_fonts.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  int _homeRefreshKey = 0;
  Uint8List? _profilePhoto;

  @override
  void initState() {
    super.initState();
    _loadProfilePhoto();
  }

  Future<void> _loadProfilePhoto() async {
    final photo = await DatabaseHelper().getProfilePhoto();
    setState(() {
      _profilePhoto = photo;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final pages = [
      Home_Page(key: ValueKey(_homeRefreshKey)),
      const AddPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.035),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Habita",
                          style: GoogleFonts.poppins(
                            color: Colors.orange,
                            fontSize: screenWidth * 0.085,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: "\nHABIT TRACKER",
                          style: GoogleFonts.poppins(
                            color: Colors.orange,
                            fontSize: screenWidth * 0.03,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: screenWidth * 0.065,
                    backgroundColor: Colors.orange,
                    backgroundImage: _profilePhoto != null
                        ? MemoryImage(_profilePhoto!)
                        : null,
                    child: _profilePhoto == null
                        ? Icon(Icons.person, color: Colors.white, size: screenWidth * 0.075)
                        : null,
                  ),
                ],
              ),
            ),
            Expanded(child: pages[_selectedIndex]),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            if (index == 0 && _selectedIndex != 0) {
              _homeRefreshKey++;
            }
            if (_selectedIndex == 2 && index != 2) {
              _loadProfilePhoto();
            }
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle, size: 32),
            label: 'Add Task',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
