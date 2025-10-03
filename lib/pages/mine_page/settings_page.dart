// lib/pages/mine_page/settings_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Settings State
  bool _notificationsEnabled = true;
  bool _darkMode = true;
  bool _autoPlayVideos = true;
  bool _saveDataMode = false;
  bool _biometricEnabled = false;
  String _language = '简体中文';
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _darkMode = prefs.getBool('darkMode') ?? true;
      _autoPlayVideos = prefs.getBool('autoPlay') ?? true;
      _saveDataMode = prefs.getBool('saveData') ?? false;
      _biometricEnabled = prefs.getBool('biometric') ?? false;
      _language = prefs.getString('language') ?? '简体中文';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0B14),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Settings List
            Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Account Section
                    _buildSection('账号与安全'),
                    _buildTile(
                      icon: CupertinoIcons.person_circle,
                      title: '账号管理',
                      subtitle: '修改密码、绑定手机',
                      onTap: () => _navigateTo('account'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.shield,
                      title: '隐私设置',
                      subtitle: '谁可以看我的内容',
                      onTap: () => _navigateTo('privacy'),
                    ),
                    _buildSwitchTile(
                      icon: CupertinoIcons.lock,
                      title: '生物识别登录',
                      subtitle: '使用指纹或面容解锁',
                      value: _biometricEnabled,
                      onChanged: (value) {
                        setState(() => _biometricEnabled = value);
                        _saveSetting('biometric', value);
                      },
                    ),
                    
                    // Notifications Section
                    _buildSection('通知设置'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.bell,
                      title: '推送通知',
                      subtitle: '接收新消息和更新',
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                        _saveSetting('notifications', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.chat_bubble_2,
                      title: '消息设置',
                      subtitle: '消息提醒、免打扰',
                      onTap: () => _navigateTo('messages'),
                    ),
                    
                    // Display Section
                    _buildSection('显示与外观'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.moon,
                      title: '深色模式',
                      subtitle: '降低屏幕亮度保护眼睛',
                      value: _darkMode,
                      onChanged: (value) {
                        setState(() => _darkMode = value);
                        _saveSetting('darkMode', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.textformat,
                      title: '字体大小',
                      subtitle: '调整应用字体大小',
                      onTap: () => _navigateTo('fontSize'),
                    ),
                    _buildLanguageTile(),
                    
                    // Data & Storage Section
                    _buildSection('数据与存储'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.play_circle,
                      title: '自动播放视频',
                      subtitle: 'WiFi下自动播放',
                      value: _autoPlayVideos,
                      onChanged: (value) {
                        setState(() => _autoPlayVideos = value);
                        _saveSetting('autoPlay', value);
                      },
                    ),
                    _buildSwitchTile(
                      icon: CupertinoIcons.arrow_down_circle,
                      title: '省流量模式',
                      subtitle: '减少数据使用',
                      value: _saveDataMode,
                      onChanged: (value) {
                        setState(() => _saveDataMode = value);
                        _saveSetting('saveData', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.trash,
                      title: '清理缓存',
                      subtitle: '释放存储空间',
                      onTap: _clearCache,
                    ),
                    
                    // About Section
                    _buildSection('关于'),
                    _buildTile(
                      icon: CupertinoIcons.info_circle,
                      title: '关于小红书',
                      subtitle: '版本 1.0.0',
                      onTap: () => _navigateTo('about'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.doc_text,
                      title: '用户协议',
                      subtitle: '服务条款与隐私政策',
                      onTap: () => _navigateTo('terms'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.question_circle,
                      title: '帮助与反馈',
                      subtitle: '常见问题、意见反馈',
                      onTap: () => _navigateTo('help'),
                    ),
                    
                    // Logout Button
                    Container(
                      margin: EdgeInsets.all(20),
                      child: GestureDetector(
                        onTap: _logout,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '退出登录',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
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
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          Text(
            '设置',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white54,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF00D4FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Color(0xFF00D4FF), size: 20),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white30,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF00D4FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFF00D4FF), size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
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
            activeColor: Color(0xFF00D4FF),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile() {
    return GestureDetector(
      onTap: _selectLanguage,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF00D4FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                CupertinoIcons.globe,
                color: Color(0xFF00D4FF),
                size: 20,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '语言',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _language,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white30,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateTo(String page) {
    // Navigate to specific settings page
  }

  void _selectLanguage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF1A1B2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption('简体中文'),
              _buildLanguageOption('繁體中文'),
              _buildLanguageOption('English'),
              _buildLanguageOption('日本語'),
              _buildLanguageOption('한국어'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(String language) {
    return GestureDetector(
      onTap: () {
        setState(() => _language = language);
        _saveSetting('language', language);
        Navigator.pop(context);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Text(
              language,
              style: TextStyle(
                color: _language == language ? Color(0xFF00D4FF) : Colors.white,
                fontSize: 16,
              ),
            ),
            Spacer(),
            if (_language == language)
              Icon(Icons.check, color: Color(0xFF00D4FF), size: 20),
          ],
        ),
      ),
    );
  }

  void _clearCache() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1A1B2E),
        title: Text('清理缓存', style: TextStyle(color: Colors.white)),
        content: Text(
          '确定要清理所有缓存吗？',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('缓存已清理'),
                  backgroundColor: Colors.green[600],
                ),
              );
            },
            child: Text('确定', style: TextStyle(color: Color(0xFF00D4FF))),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1A1B2E),
        title: Text('退出登录', style: TextStyle(color: Colors.white)),
        content: Text(
          '确定要退出登录吗？',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('退出', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await _auth.signOut();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
}
