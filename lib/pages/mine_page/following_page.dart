// lib/pages/mine_page/following_page.dart (EN localized + small polish)

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FollowingPage extends StatefulWidget {
  const FollowingPage({Key? key}) : super(key: key);

  @override
  _FollowingPageState createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _searchController = TextEditingController();
  
  List<Map<String, dynamic>> _followingList = [];
  List<Map<String, dynamic>> _filteredList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFollowing();
    _searchController.addListener(_filterList);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFollowing() async {
    setState(() => _isLoading = true);
    
    try {
      final String uid = _auth.currentUser?.uid ?? '';
      if (uid.isEmpty) return;
      final QuerySnapshot followingSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('following')
          .get();
      
      final List<Map<String, dynamic>> following = [];
      for (final doc in followingSnapshot.docs) {
        final DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(doc.id)
            .get();
        
        if (userDoc.exists) {
          following.add({
            'id': doc.id,
            ...userDoc.data() as Map<String, dynamic>,
          });
        }
      }
      
      if (!mounted) return;
      setState(() {
        _followingList = following;
        _filteredList = following;
      });
    } catch (e) {
      // ignore: avoid_print
      print('Error loading following: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterList() {
    final String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredList = _followingList.where((user) {
        return (user['name'] as String?)?.toLowerCase().contains(query) ?? false;
      }).toList();
    });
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
            
            // Search Bar
            _buildSearchBar(),
            
            // Following List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF00D4FF),
                        ),
                      ),
                    )
                  : _filteredList.isEmpty
                      ? _buildEmptyState()
                      : _buildFollowingList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Following',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_followingList.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(CupertinoIcons.search, color: Colors.white54, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Search people you follow…',
                hintStyle: TextStyle(color: Colors.white30),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.person_2,
            size: 64,
            color: Colors.white30,
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'You haven\'t followed anyone yet'
                : 'No users found',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowingList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _filteredList.length,
      itemBuilder: (context, index) {
        final user = _filteredList[index];
        return _buildUserCard(user);
      },
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF00D4FF).withOpacity(0.5),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: (user['profileImageUrl'] as String?)?.isNotEmpty == true
                  ? CachedNetworkImage(
                      imageUrl: user['profileImageUrl'],
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey[800],
                      child: Icon(Icons.person, color: Colors.grey[600]),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (user['name'] as String?)?.isNotEmpty == true ? user['name'] : 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user['followers'] ?? 0} followers',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Unfollow Button
          GestureDetector(
            onTap: () => _unfollowUser(user),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: const Text(
                'Following',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _unfollowUser(Map<String, dynamic> user) async {
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1B2E),
        title: const Text(
          'Unfollow',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to unfollow ${user['name'] ?? 'this user'}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm', style: TextStyle(color: Color(0xFFFF4B7D))),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        final String uid = _auth.currentUser?.uid ?? '';
        if (uid.isEmpty) return;
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('following')
            .doc(user['id'])
            .delete();
        
        if (!mounted) return;
        setState(() {
          _followingList.removeWhere((u) => u['id'] == user['id']);
          _filteredList.removeWhere((u) => u['id'] == user['id']);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unfollowed'),
            backgroundColor: Colors.grey[700],
          ),
        );
      } catch (e) {
        // ignore: avoid_print
        print('Error unfollowing user: $e');
      }
    }
  }
}
