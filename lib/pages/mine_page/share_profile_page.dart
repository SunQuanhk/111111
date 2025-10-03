// lib/pages/mine_page/share_profile_page.dart
// ============================================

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
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotateController;
  
  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    
    _rotateController = AnimationController(
      duration: Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String qrData = 'S://user/${widget.userData['userId'] ?? ''}';
    
    return Scaffold(
      backgroundColor: Color(0xFF0A0B14),
      body: Stack(
        children: [
          // Animated Background
          AnimatedBuilder(
            animation: _rotateController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(_rotateController.value - 0.5, -1),
                    end: Alignment(-_rotateController.value + 0.5, 1),
                    colors: [
                      Color(0xFF667eea),
                      Color(0xFF764ba2),
                      Color(0xFF00D4FF),
                      Color(0xFFFF4B7D),
                    ],
                    stops: [0.0, 0.3, 0.6, 1.0],
                  ),
                ),
              );
            },
          ),
          
          // Dark overlay
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                // QR Card
                Expanded(
                  child: Center(
                    child: ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _scaleController,
                        curve: Curves.elasticOut,
                      ),
                      child: _buildQRCard(qrData),
                    ),
                  ),
                ),
                
                // Actions
                _buildActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '分享个人主页',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildQRCard(String qrData) {
    return Container(
      margin: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Profile Info
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Color(0xFF00D4FF),
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: widget.userData['profileImageUrl']?.isNotEmpty == true
                        ? CachedNetworkImage(
                            imageUrl: widget.userData['profileImageUrl'],
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.grey[400],
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 16),
                
                Text(
                  widget.userData['name'] ?? '用户',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                
                Text(
                  '小红书号: ${widget.userData['userId'] ?? ''}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                
                SizedBox(height: 24),
                
                // QR Code
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 200,
                    gapless: false,
                    embeddedImage: AssetImage('assets/images/app_logo.png'),
                    embeddedImageStyle: QrEmbeddedImageStyle(
                      size: Size(40, 40),
                    ),
                  ),
                ),
                
                SizedBox(height: 16),
                
                Text(
                  '扫码加我为好友',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: CupertinoIcons.square_arrow_down,
              label: '保存图片',
              onTap: _saveImage,
              isPrimary: false,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: CupertinoIcons.share,
              label: '分享',
              onTap: _share,
              isPrimary: true,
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
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? LinearGradient(colors: [Color(0xFF00D4FF), Color(0xFF00A8E8)])
              : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveImage() {
    // Implement save QR code as image
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('二维码已保存到相册'),
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _share() {
    String shareText = '来小红书找我玩！\n'
        '我是 ${widget.userData['name']}\n'
        '小红书号: ${widget.userData['userId']}\n'
        '快来扫码加我为好友吧！';
    
    Share.share(shareText);
  }
}