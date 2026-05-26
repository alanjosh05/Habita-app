import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/helpers/database_helper.dart';

class ProfileImagePicker extends StatefulWidget {
  const ProfileImagePicker({super.key});

  @override
  ProfileImagePickerState createState() => ProfileImagePickerState();
}

class ProfileImagePickerState extends State<ProfileImagePicker> {
  Uint8List? _pickedProfileImageBytes;
  bool _isHovered = false;
  String _initials = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final photo = await DatabaseHelper().getProfilePhoto();
    final info = await DatabaseHelper().getProfileInfo();
    final name = info['name'] ?? '';
    setState(() {
      _pickedProfileImageBytes = photo;
      _initials = _getInitials(name);
    });
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return '';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final avatarSize = screenWidth * 0.4;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: avatarSize,
            width: avatarSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _pickedProfileImageBytes == null
                  ? Colors.black
                  : Colors.white.withValues(alpha: 0.4),
              shape: BoxShape.circle,
              image: _pickedProfileImageBytes != null
                  ? DecorationImage(
                      image: MemoryImage(_pickedProfileImageBytes!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _pickedProfileImageBytes == null
                ? _initials.isNotEmpty
                    ? Text(
                        _initials,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.09,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : Icon(Icons.person, color: Colors.white, size: screenWidth * 0.15)
                : null,
          ),
          AnimatedOpacity(
            opacity: _isHovered ? 0.7 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              height: avatarSize,
              width: avatarSize,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
            ),
          ),
          InkWell(
            onTap: _pickImage,
            child: AnimatedOpacity(
              opacity: _isHovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: screenWidth * 0.12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (result != null) {
      Uint8List? fileBytes = result.files.first.bytes;
      // On mobile, bytes may be null — read from path instead
      if (fileBytes == null && result.files.first.path != null) {
        fileBytes = await File(result.files.first.path!).readAsBytes();
      }
      if (fileBytes != null) {
        await DatabaseHelper().saveProfilePhoto(fileBytes);
        setState(() {
          _pickedProfileImageBytes = fileBytes;
        });
      }
    }
  }
}
