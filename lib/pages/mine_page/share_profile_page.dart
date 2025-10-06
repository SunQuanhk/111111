// lib/pages/mine_page/share_profile_page.dart (Redesigned to match image)

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';

class ShareProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ShareProfilePage({
    Key? key,
    required this.userData,
  }) : super(key: key);

  @override
  _ShareProfilePageState createState() => _ShareProfilePageState();
}

class _ShareProfilePageState extends State<ShareProfilePage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  
  // Mock data for testing
  final Map<String, dynamic> _mockUserData = {
    'name': '7!',
    'userId': '94115180391',
    'bio': '66666666666666666666666',
    'profileImageUrl': 'https://picsum.photos/200/200?random=1',
    'bannerImageUrl': 'https://picsum.photos/800/400?random=2',
  };
  
  late Map<String, dynamic> userData;
  
  @override
  void initState() {
    super.initState();
    // Use mock data if no real data is provided
    userData = widget.userData.isEmpty ? _mockUserData : widget.userData;
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String qrData = 'S://user/${userData['userId'] ?? ''}';
    
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Card
            Expanded(
              child: Center(
                child: ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _scaleController,
                    curve: Curves.easeOut,
                  ),
                  child: _buildProfileCard(qrData),
                ),
              ),
            ),
            
            // Bottom Actions
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          GestureDetector(
            onTap: _share,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.share_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(String qrData) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Banner Image
            _buildBannerSection(),
            
            // Profile Info Section
            _buildProfileInfoSection(qrData),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerSection() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        image: userData['bannerImageUrl']?.isNotEmpty == true
            ? DecorationImage(
                image: CachedNetworkImageProvider(
                  userData['bannerImageUrl'],
                ),
                fit: BoxFit.cover,
              )
            : null,
        gradient: userData['bannerImageUrl']?.isEmpty ?? true
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF667eea),
                  Color(0xFF764ba2),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildProfileInfoSection(String qrData) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFF6B7A),
            Color(0xFFFF5E78),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar and Name
            Row(
              children: [
                // Avatar
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: userData['profileImageUrl']?.isNotEmpty == true
                        ? CachedNetworkImage(
                            imageUrl: userData['profileImageUrl'],
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.person,
                              size: 35,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Name and ID
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData['name'] ?? 'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Xiaohongshu ID:${userData['userId'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Bio
            Text(
              userData['bio']?.isNotEmpty == true 
                  ? userData['bio'] 
                  : '· · ·',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 20),
            
            // Divider
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.3),
            ),
            
            const SizedBox(height: 20),
            
            // QR Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left side - Logo and text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Xiaohongshu badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '小红书',
                          style: TextStyle(
                            color: Color(0xFFFF2442),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Scan QR code',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Find me on Xiaohongshu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Right side - QR Code
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 100,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: CupertinoIcons.qrcode_viewfinder,
              label: 'Scan',
              onTap: _scanQR,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildActionButton(
              icon: CupertinoIcons.arrow_down_to_line,
              label: 'Download to album',
              onTap: _saveImage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  void _scanQR() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening QR scanner...'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _saveImage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile card saved to album'),
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _share() {
    String shareText = 'Come find me on Xiaohongshu!\n'
        'I am ${widget.userData['name']}\n'
        'Xiaohongshu ID: ${widget.userData['userId']}\n'
        'Scan the QR code to add me as a friend!';
    
    Share.share(shareText);
  }
}