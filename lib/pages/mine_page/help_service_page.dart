import 'package:flutter/material.dart';

class HelpServicePage extends StatelessWidget {
  HelpServicePage({super.key});

  final List<Map<String, dynamic>> helpCategories = [
    {
      'title': 'FAQs',
      'icon': Icons.help_outline,
      'items': [
        'How do I publish a note?',
        'How can I gain more followers?',
        'How do I enable creator benefits?',
        'How do I withdraw earnings?',
      ],
    },
    {
      'title': 'Account Issues',
      'icon': Icons.account_circle,
      'items': [
        'What if I forgot my password?',
        'How do I change my phone number?',
        'My account is restricted—what should I do?',
        'How do I delete my account?',
      ],
    },
    {
      'title': 'Shopping Issues',
      'icon': Icons.shopping_bag,
      'items': [
        'How to return or exchange?',
        'Order cannot be paid',
        'Item does not match description',
        'Track shipment',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('Help & Support'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _buildSearchBar(),
          const SizedBox(height: 20),
          _buildQuickActions(context),
          const SizedBox(height: 20),
          ...helpCategories.map((category) => _buildHelpCategory(category)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: Colors.grey[500]),
          const SizedBox(width: 10),
          const Expanded(
            child: TextField(
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search issues',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionCard(
            icon: Icons.chat,
            title: 'Live Chat',
            subtitle: 'Hours 09:00–22:00',
            color: Colors.green,
            onTap: () => _openOnlineService(context),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionCard(
            icon: Icons.phone,
            title: 'Phone Support',
            subtitle: '400-123-4567',
            color: Colors.blue,
            onTap: _callService,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.7), color],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCategory(Map<String, dynamic> category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(category['icon'], color: Colors.purpleAccent),
          title: Text(
            category['title'],
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          children: (category['items'] as List).map((item) {
            return ListTile(
              title: Text(
                item,
                style: TextStyle(color: Colors.grey[300], fontSize: 14),
              ),
              trailing: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[600]),
              onTap: () {},
            );
          }).toList(),
        ),
      ),
    );
  }

  void _openOnlineService(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F36),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 300,
        child: Column(
          children: [
            const Text(
              'Live Chat',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Text(
                  'Connecting to an agent…',
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
            ),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Type your question',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.send, color: Colors.purpleAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _callService() {
    // Implement phone call functionality
  }
}