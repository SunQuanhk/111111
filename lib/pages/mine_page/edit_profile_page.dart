// lib/pages/mine_page/edit_profile_page.dart (EN localized + minor fixes)

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final Function(Map<String, dynamic>) onSave;

  const EditProfilePage({
    Key? key,
    required this.userData,
    required this.onSave, required profile,
  }) : super(key: key);

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage>
    with TickerProviderStateMixin {
  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _userIdController;
  late AnimationController _animationController;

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

  // Form validation
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userData['name']);
    _bioController = TextEditingController(text: widget.userData['bio'] ?? '');
    _userIdController = TextEditingController(text: widget.userData['userId']);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _userIdController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B14),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A0B14),
                  Color(0xFF1A1B2E),
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // App Bar
                _buildAppBar(),

                // Form
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Banner Section
                            _buildBannerSection(),
                            const SizedBox(height: 20),

                            // Avatar Section
                            _buildAvatarSection(),
                            const SizedBox(height: 30),

                            // Name Field
                            _buildTextField(
                              controller: _nameController,
                              label: 'Nickname',
                              icon: CupertinoIcons.person,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter a nickname';
                                }
                                if (value!.length > 20) {
                                  return 'Nickname cannot exceed 20 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // User ID Field
                            _buildTextField(
                              controller: _userIdController,
                              label: 'User ID',
                              icon: CupertinoIcons.number,
                              enabled: false,
                              helperText: 'User ID cannot be changed',
                            ),
                            const SizedBox(height: 20),

                            // Bio Field
                            _buildTextField(
                              controller: _bioController,
                              label: 'Bio',
                              icon: CupertinoIcons.text_quote,
                              maxLines: 3,
                              maxLength: 100,
                              helperText: 'Tell us about yourself',
                            ),
                            const SizedBox(height: 20),

                            // Additional Settings
                            _buildSectionTitle('Privacy settings'),
                            _buildSwitchTile(
                              title: 'Private account',
                              subtitle: 'Approval required to view your content',
                              value: widget.userData['isPrivate'] ?? false,
                              onChanged: (value) {},
                            ),
                            _buildSwitchTile(
                              title: 'Online status',
                              subtitle: 'Show last active time',
                              value: widget.userData['showOnlineStatus'] ?? true,
                              onChanged: (value) {},
                            ),

                            const SizedBox(height: 30),

                            // Gender Selection
                            _buildSectionTitle('Gender'),
                            _buildGenderSelector(),

                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Save Button
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: SafeArea(
              child: _buildSaveButton(),
            ),
          ),

          // Loading Overlay
          if (_isSaving)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'Edit Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _buildBannerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Banner'),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickBannerImage,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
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
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.camera_fill,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          _buildSectionTitle('Avatar'),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickAvatarImage,
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00D4FF).withOpacity(0.5),
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: _newAvatarFile != null
                        ? Image.file(
                            _newAvatarFile!,
                            fit: BoxFit.cover,
                          )
                        : widget.userData['profileImageUrl']?.isNotEmpty == true
                            ? CachedNetworkImage(
                                imageUrl: widget.userData['profileImageUrl'],
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: Colors.grey[800],
                                ),
                              )
                            : Container(
                                color: Colors.grey[800],
                                child: Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey[600],
                                ),
                              ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D4FF),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0B14),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      CupertinoIcons.camera_fill,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    int maxLines = 1,
    int? maxLength,
    String? helperText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            validator: validator,
            style: TextStyle(
              color: enabled ? Colors.white : Colors.white54,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: Colors.white54,
                size: 20,
              ),
              hintText: helperText,
              hintStyle: const TextStyle(
                color: Colors.white30,
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              counterStyle: const TextStyle(
                color: Colors.white30,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF00D4FF),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderSelector() {
    String currentGender = widget.userData['gender'] ?? 'male';

    return Row(
      children: [
        Expanded(
          child: _buildGenderOption(
            label: 'Male',
            value: 'male',
            isSelected: currentGender == 'male',
            icon: Icons.male,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGenderOption(
            label: 'Female',
            value: 'female',
            isSelected: currentGender == 'female',
            icon: Icons.female,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGenderOption(
            label: 'Other',
            value: 'other',
            isSelected: currentGender == 'other',
            icon: Icons.transgender,
          ),
        ),
      ],
    );
  }

  Widget _buildGenderOption({
    required String label,
    required String value,
    required bool isSelected,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.userData['gender'] = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00D4FF).withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00D4FF)
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00D4FF) : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF00D4FF) : Colors.white54,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _saveProfile,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00D4FF), Color(0xFF00A8E8)],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00D4FF).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'Save',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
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
    if (!_formKey.currentState!.validate()) return;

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
        'name': _nameController.text,
        'bio': _bioController.text,
        'gender': widget.userData['gender'] ?? 'other',
      };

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
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully'),
          backgroundColor: Colors.green[600],
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      // ignore: avoid_print
      print('Error saving profile: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Saving failed, please try again'),
          backgroundColor: Colors.red[600],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}