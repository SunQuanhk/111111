// lib/pages/mine_page/navigation_drawer_page.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';

class NavigationDrawerPage extends StatelessWidget {
  final Map<String, dynamic>? profile;
  
  const NavigationDrawerPage({
    Key? key,
    this.profile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userData = profile ?? {
      'name': 'User',
      'userId': '...',
      'profileImageUrl': null,
    };
    
    return Drawer(
      backgroundColor: Color(0xFF0A0B14),
      child: Column(
        children: [
          // Header
          _buildHeader(context, userData),
          
          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.person,
                  title: '个人主页',
                  badge: null,
                  onTap: () => Navigator.pop(context),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.bell,
                  title: '消息通知',
                  badge: '3',
                  onTap: () => _navigateTo(context, '/messages'),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.bookmark,
                  title: '我的收藏',
                  badge: null,
                  onTap: () => _navigateTo(context, '/bookmarks'),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.time,
                  title: '浏览历史',
                  badge: null,
                  onTap: () => _navigateTo(context, '/history'),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.doc_text,
                  title: '我的草稿',
                  badge: '2',
                  onTap: () => _navigateTo(context, '/drafts'),
                ),
                
                Divider(color: Colors.white10, height: 32),
                
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.gift,
                  title: '每日任务',
                  badge: 'NEW',
                  badgeColor: Colors.red,
                  onTap: () => _navigateTo(context, '/tasks'),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.star,
                  title: '会员中心',
                  badge: null,
                  onTap: () => _navigateTo(context, '/vip'),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.money_dollar_circle,
                  title: '我的钱包',
                  badge: null,
                  onTap: () => _navigateTo(context, '/wallet'),
                ),
                
                Divider(color: Colors.white10, height: 32),
                
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.moon,
                  title: '深色模式',
                  trailing: CupertinoSwitch(
                    value: true,
                    onChanged: (value) {},
                    activeColor: Color(0xFF00D4FF),
                  ),
                ),
                _buildMenuItem(
                  context: context,
                  icon: CupertinoIcons.settings,
                  title: '设置',
                  badge: null,
                  onTap: () => _navigateTo(context, '/settings'),
                ),
              ],
            ),
          ),
          
          // Footer
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Map<String, dynamic> userData) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
          ],
        ),
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 3,
              ),
            ),
            child: ClipOval(
              child: userData['profileImageUrl'] != null
                  ? CachedNetworkImage(
                      imageUrl: userData['profileImageUrl'],
                      fit: BoxFit.cover,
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
          SizedBox(height: 12),
          
          // Name
          Text(
            userData['name'] ?? 'User',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          
          // User ID
          Text(
            '小红书号: ${userData['userId'] ?? ''}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 16),
          
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('关注', userData['following'] ?? 0),
              _buildStatItem('粉丝', userData['followers'] ?? 0),
              _buildStatItem('获赞', userData['likes'] ?? 0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? badge,
    Color? badgeColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFF00D4FF), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
        ),
      ),
      trailing: trailing ??
          (badge != null
              ? Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor ?? Color(0xFF00D4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white10,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '版本 1.0.0',
              style: TextStyle(
                color: Colors.white30,
                fontSize: 12,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _showAboutDialog(context),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.info_circle,
                  color: Colors.white30,
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  '关于',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, String route) {
    Navigator.pop(context);
    // Navigate to specific route
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1A1B2E),
        title: Text(
          '关于小红书',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.heart_fill,
              color: Color(0xFFFF4B7D),
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              '小红书 v1.0.0',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '标记我的生活',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 16),
            Text(
              '© 2024 Xiaohongshu',
              style: TextStyle(
                color: Colors.white30,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '确定',
              style: TextStyle(color: Color(0xFF00D4FF)),
            ),
          ),
        ],
      ),
    );
  }
}