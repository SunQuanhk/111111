
import 'package:flutter/material.dart';

// ============================================
// lib/pages/mine_page/discover_friends_page.dart 
// ============================================
class DiscoverFriendsPage extends StatefulWidget {
  const DiscoverFriendsPage({super.key});
  @override
  State<DiscoverFriendsPage> createState() => _DiscoverFriendsPageState();
}

class _DiscoverFriendsPageState extends State<DiscoverFriendsPage> {
  List<Map<String, dynamic>> suggestedFriends = [
    {
      'name': 'Game Pro',
      'bio': 'Shares game guides and epic moments',
      'followers': '102K', // 10.2万
      'avatar': Colors.blue
    },
    {
      'name': 'Food Blogger',
      'bio': 'Restaurant hunts | Cooking',
      'followers': '58K', // 5.8万
      'avatar': Colors.orange
    },
    {
      'name': 'Travel Photographer',
      'bio': 'Capturing the world through the lens',
      'followers': '89K', // 8.9万
      'avatar': Colors.green
    },
    {
      'name': 'Daily Outfits',
      'bio': 'OOTD fashion shares',
      'followers': '32K', // 3.2万
      'avatar': Colors.pink
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text("Discover Friends"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          // Import Contacts Section
          _buildImportSection(),
          const SizedBox(height: 20),

          // Suggested Friends Section
          _buildSectionTitle("Suggested to Follow"),
          const SizedBox(height: 15),
          ...suggestedFriends.map((friend) => _buildFriendCard(friend)),

          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: () => _loadMoreFriends(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text("See More"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purpleAccent.withOpacity(0.3),
            Colors.blueAccent.withOpacity(0.3)
          ],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Icon(Icons.contacts, size: 50, color: Colors.white),
          const SizedBox(height: 10),
          const Text(
            "Import Contacts",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Quickly find your friends",
            style: TextStyle(color: Colors.grey[300], fontSize: 14),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildImportButton(Icons.phone_android, "Phone Contacts"),
              const SizedBox(width: 20),
              _buildImportButton(Icons.wechat, "WeChat Friends"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportButton(IconData icon, String label) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFriendCard(Map<String, dynamic> friend) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: friend['avatar'],
            ),
            child: Center(
              child: Text(
                (friend['name'] as String).characters.first,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend['name'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  friend['bio'],
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "${friend['followers']} followers",
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: const Text("Follow", style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showSearch(
      context: context,
      delegate: FriendSearchDelegate(),
    );
  }

  void _loadMoreFriends() {
    // Load more friends
  }
}

class FriendSearchDelegate extends SearchDelegate {
  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      primaryColor: const Color(0xFF1A1F36),
      scaffoldBackgroundColor: const Color(0xFF0A0E21),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.grey),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear, color: Colors.white),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0E21),
      child: Center(
        child: Text(
          'Search results: $query',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0E21),
      child: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.search, color: Colors.grey),
            title: Text('Search by user ID', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

