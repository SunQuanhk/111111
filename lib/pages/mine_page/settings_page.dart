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

  // Settings state
  bool _notificationsEnabled = true;
  bool _darkMode = true;
  bool _autoPlayVideos = true;
  bool _saveDataMode = false;
  bool _biometricEnabled = false;
  String _language = 'English';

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
      _language = prefs.getString('language') ?? 'English';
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
      backgroundColor: const Color(0xFF0A0B14),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Settings list
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Account Section
                    _buildSection('Account & Security'),
                    _buildTile(
                      icon: CupertinoIcons.person_circle,
                      title: 'Account Management',
                      subtitle: 'Change password, bind phone',
                      onTap: () => _navigateTo('account'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.shield,
                      title: 'Privacy Settings',
                      subtitle: 'Who can see my content',
                      onTap: () => _navigateTo('privacy'),
                    ),
                    _buildSwitchTile(
                      icon: CupertinoIcons.lock,
                      title: 'Biometric Login',
                      subtitle: 'Use fingerprint or face unlock',
                      value: _biometricEnabled,
                      onChanged: (value) {
                        setState(() => _biometricEnabled = value);
                        _saveSetting('biometric', value);
                      },
                    ),

                    // Notification Section
                    _buildSection('Notifications'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.bell,
                      title: 'Push Notifications',
                      subtitle: 'Receive new messages and updates',
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                        _saveSetting('notifications', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.chat_bubble_2,
                      title: 'Message Settings',
                      subtitle: 'Message alerts, Do Not Disturb',
                      onTap: () => _navigateTo('messages'),
                    ),

                    // Display Section
                    _buildSection('Display & Appearance'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.moon,
                      title: 'Dark Mode',
                      subtitle: 'Reduce screen brightness for eye comfort',
                      value: _darkMode,
                      onChanged: (value) {
                        setState(() => _darkMode = value);
                        _saveSetting('darkMode', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.textformat,
                      title: 'Font Size',
                      subtitle: 'Adjust app text size',
                      onTap: () => _navigateTo('fontSize'),
                    ),
                    _buildLanguageTile(),

                    // Data & Storage Section
                    _buildSection('Data & Storage'),
                    _buildSwitchTile(
                      icon: CupertinoIcons.play_circle,
                      title: 'Auto-Play Videos',
                      subtitle: 'Auto-play on Wi-Fi',
                      value: _autoPlayVideos,
                      onChanged: (value) {
                        setState(() => _autoPlayVideos = value);
                        _saveSetting('autoPlay', value);
                      },
                    ),
                    _buildSwitchTile(
                      icon: CupertinoIcons.arrow_down_circle,
                      title: 'Data Saver Mode',
                      subtitle: 'Reduce data usage',
                      value: _saveDataMode,
                      onChanged: (value) {
                        setState(() => _saveDataMode = value);
                        _saveSetting('saveData', value);
                      },
                    ),
                    _buildTile(
                      icon: CupertinoIcons.trash,
                      title: 'Clear Cache',
                      subtitle: 'Free up storage space',
                      onTap: _clearCache,
                    ),

                    // About Section
                    _buildSection('About'),
                    _buildTile(
                      icon: CupertinoIcons.info_circle,
                      title: 'About RedBook',
                      subtitle: 'Version 1.0.0',
                      onTap: () => _navigateTo('about'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.doc_text,
                      title: 'User Agreement',
                      subtitle: 'Terms of Service & Privacy Policy',
                      onTap: () => _navigateTo('terms'),
                    ),
                    _buildTile(
                      icon: CupertinoIcons.question_circle,
                      title: 'Help & Feedback',
                      subtitle: 'FAQ and feedback',
                      onTap: () => _navigateTo('help'),
                    ),

                    // Logout Button
                    Container(
                      margin: const EdgeInsets.all(20),
                      child: GestureDetector(
                        onTap: _logout,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Log Out',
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

                    const SizedBox(height: 20),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: const [
          Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 24),
          SizedBox(width: 16),
          Text(
            'Settings',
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title,
        style: const TextStyle(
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
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF00D4FF), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white30, size: 16),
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
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00D4FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF00D4FF), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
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

  Widget _buildLanguageTile() {
    return GestureDetector(
      onTap: _selectLanguage,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(CupertinoIcons.globe,
                  color: Color(0xFF00D4FF), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Language',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(_language,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white30, size: 16),
          ],
        ),
      ),
    );
  }

  void _navigateTo(String page) {
    // Navigation logic placeholder
  }

  void _selectLanguage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1B2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption('Simplified Chinese'),
              _buildLanguageOption('Traditional Chinese'),
              _buildLanguageOption('English'),
              _buildLanguageOption('Japanese'),
              _buildLanguageOption('Korean'),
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Text(
              language,
              style: TextStyle(
                color: _language == language
                    ? const Color(0xFF00D4FF)
                    : Colors.white,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            if (_language == language)
              const Icon(Icons.check, color: Color(0xFF00D4FF), size: 20),
          ],
        ),
      ),
    );
  }

  void _clearCache() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1B2E),
        title: const Text('Clear Cache', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to clear all cache?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cache cleared'),
                  backgroundColor: Colors.green[600],
                ),
              );
            },
            child: const Text('Confirm',
                style: TextStyle(color: Color(0xFF00D4FF))),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1B2E),
        title: const Text('Log Out', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to log out?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: Colors.red)),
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
