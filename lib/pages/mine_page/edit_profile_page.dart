// lib/pages/mine_page/edit_profile_page.dart (Redesigned to match image)

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final Function(Map<String, dynamic>) onSave;

  const EditProfilePage({
    Key? key,
    required this.userData,
    required this.onSave,
    required profile,
  }) : super(key: key);

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Firebase
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // State
  final ImagePicker _picker = ImagePicker();
  bool _isSaving = false;
  File? _newAvatarFile;
  File? _newBannerFile;
  String? _newAvatarUrl;
  String? _newBannerUrl;

  // Editable fields
  String _name = '';
  String _bio = '';
  String _gender = 'Male';
  DateTime? _birthday;
  String _region = '';
  String _occupation = '';
  String _school = '';

  @override
  void initState() {
    super.initState();
    _name = widget.userData['name'] ?? '';
    _bio = widget.userData['bio'] ?? '';
    _gender = widget.userData['gender'] ?? 'Male';
    _region = widget.userData['region'] ?? '';
    _occupation = widget.userData['occupation'] ?? '';
    _school = widget.userData['school'] ?? '';
    
    // Parse birthday if exists
    if (widget.userData['birthday'] != null) {
      try {
        _birthday = DateTime.parse(widget.userData['birthday']);
      } catch (e) {
        _birthday = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 20),
                
                // Avatar Section
                _buildAvatarSection(),
                
                const SizedBox(height: 30),
                
                // Profile Fields
                _buildListItem(
                  label: 'Name',
                  value: _name.isEmpty ? 'Enter name' : _name,
                  onTap: () => _showNameDialog(),
                ),
                
                _buildListItem(
                  label: 'Xiaohongshu ID',
                  value: widget.userData['userId'] ?? '',
                  onTap: null, // Not editable
                ),
                
                _buildListItem(
                  label: 'Background',
                  value: '',
                  showBannerThumbnail: true,
                  onTap: _pickBannerImage,
                ),
                
                _buildListItem(
                  label: 'Bio',
                  value: _bio.isEmpty ? '· · ·' : _bio,
                  onTap: () => _showBioDialog(),
                ),
                
                _buildListItem(
                  label: 'Gender',
                  value: _gender,
                  onTap: () => _showGenderDialog(),
                ),
                
                _buildListItem(
                  label: 'Birthday',
                  value: _birthday != null 
                    ? '${_birthday!.year}-${_birthday!.month.toString().padLeft(2, '0')}-${_birthday!.day.toString().padLeft(2, '0')}'
                    : 'Select Birthday',
                  onTap: () => _showBirthdayPicker(),
                ),
                
                _buildListItem(
                  label: 'Region',
                  value: _region.isEmpty ? 'Select Region' : _region,
                  onTap: () => _showRegionDialog(),
                ),
                
                _buildListItem(
                  label: 'Occupation',
                  value: _occupation.isEmpty ? 'Select Occupation' : _occupation,
                  onTap: () => _showOccupationDialog(),
                ),
                
                _buildListItem(
                  label: 'School',
                  value: _school.isEmpty ? 'Select School' : _school,
                  onTap: () => _showSchoolDialog(),
                ),
                
                const SizedBox(height: 100),
              ],
            ),
          ),
          
          // Save Button
          _buildSaveButton(),
        ],
      ),
      
      // Loading Overlay
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _isSaving
        ? Container(
            color: Colors.black26,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          )
        : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Edit profile',
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: () {
            // Preview functionality
          },
          child: const Text(
            'Preview',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: GestureDetector(
        onTap: _pickAvatarImage,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: _newAvatarFile != null
                    ? Image.file(_newAvatarFile!, fit: BoxFit.cover)
                    : widget.userData['profileImageUrl']?.isNotEmpty == true
                        ? CachedNetworkImage(
                            imageUrl: widget.userData['profileImageUrl'],
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.person, size: 50, color: Colors.white),
                          ),
              ),
            ),
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Lv1',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem({
    required String label,
    required String value,
    VoidCallback? onTap,
    bool showBannerThumbnail = false,
  }) {
    final isPlaceholder = value.startsWith('Select') || value == 'Enter name' || value == '· · ·';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),
                ),
                Expanded(
                  child: showBannerThumbnail
                      ? _buildBannerThumbnail()
                      : Text(
                          value,
                          style: TextStyle(
                            color: isPlaceholder ? Colors.grey[400] : Colors.black,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.right,
                        ),
                ),
                const SizedBox(width: 8),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerThumbnail() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 60,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: _newBannerFile != null
                ? DecorationImage(
                    image: FileImage(_newBannerFile!),
                    fit: BoxFit.cover,
                  )
                : widget.userData['bannerImageUrl']?.isNotEmpty == true
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(
                          widget.userData['bannerImageUrl'],
                        ),
                        fit: BoxFit.cover,
                      )
                    : null,
            gradient: _newBannerFile == null &&
                    (widget.userData['bannerImageUrl']?.isEmpty ?? true)
                ? const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _saveProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B9D),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // Dialog methods
  void _showNameDialog() {
    final controller = TextEditingController(text: _name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your name'),
          maxLength: 20,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _name = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showBioDialog() {
    final controller = TextEditingController(text: _bio);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Bio'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Tell us about yourself'),
          maxLines: 3,
          maxLength: 100,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _bio = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showGenderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Gender'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Male', 'Female', 'Other'].map((gender) {
            return RadioListTile<String>(
              title: Text(gender),
              value: gender,
              groupValue: _gender,
              onChanged: (value) {
                setState(() => _gender = value!);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showBirthdayPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(2005, 4, 26),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _birthday = picked);
    }
  }

  void _showRegionDialog() {
    final controller = TextEditingController(text: _region);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Region'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your region'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _region = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showOccupationDialog() {
    final controller = TextEditingController(text: _occupation);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Occupation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your occupation'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _occupation = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showSchoolDialog() {
    final controller = TextEditingController(text: _school);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select School'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your school'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _school = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Image Picker Methods
  Future<void> _pickAvatarImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
    );

    if (image != null) {
      setState(() {
        _newAvatarFile = File(image.path);
      });
    }
  }

  Future<void> _pickBannerImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
    );

    if (image != null) {
      setState(() {
        _newBannerFile = File(image.path);
      });
    }
  }

  // Save Profile
  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);

    try {
      final String uid = _auth.currentUser?.uid ?? '';

      // Upload avatar if changed
      if (_newAvatarFile != null) {
        final Reference ref = _storage.ref().child('avatars/$uid.jpg');
        await ref.putFile(_newAvatarFile!);
        _newAvatarUrl = await ref.getDownloadURL();
      }

      // Upload banner if changed
      if (_newBannerFile != null) {
        final Reference ref = _storage.ref().child('banners/$uid.jpg');
        await ref.putFile(_newBannerFile!);
        _newBannerUrl = await ref.getDownloadURL();
      }

      // Update Firestore
      final Map<String, dynamic> updateData = {
        'name': _name,
        'bio': _bio,
        'gender': _gender,
        'region': _region,
        'occupation': _occupation,
        'school': _school,
      };

      if (_birthday != null) {
        updateData['birthday'] = _birthday!.toIso8601String();
      }

      if (_newAvatarUrl != null) {
        updateData['profileImageUrl'] = _newAvatarUrl;
      }

      if (_newBannerUrl != null) {
        updateData['bannerImageUrl'] = _newBannerUrl;
      }

      await _firestore.collection('users').doc(uid).update(updateData);

      // Update local data
      widget.userData.addAll(updateData);
      widget.onSave(widget.userData);

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error saving profile: $e');
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saving failed, please try again'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}