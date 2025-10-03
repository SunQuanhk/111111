// lib/pages/mine_page/followers_page.dart (EN localized + small polish)
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FollowersPage extends StatefulWidget {
  const FollowersPage({Key? key}) : super(key: key);

  @override
  _FollowersPageState createState() => _FollowersPageState();
}

class _FollowersPageState extends State<FollowersPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Map<String, dynamic>> _followersList = [];
  Set<String> _followingSet = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFollowers();
  }

  Future<void> _loadFollowers() async {
    setState(() => _isLoading = true);
    
    try {
      final String uid = _auth.currentUser?.uid ?? '';
      if (uid.isEmpty) return;
      
      // Load followers (users whose 'following' array contains me)
      final QuerySnapshot followersSnapshot = await _firestore
          .collection('users')
          .where('following', arrayContains: uid)
          .get();
      
      // Load current user's following list (subcollection schema)
      final QuerySnapshot followingSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('following')
          .get();
      
      _followingSet = followingSnapshot.docs.map((doc) => doc.id).toSet();
      
      final List<Map<String, dynamic>> followers = followersSnapshot.docs.map((doc) => {
            'id': doc.id,
            ...doc.data() as Map<String, dynamic>,
          }).toList();
      
      if (!mounted) return;
      setState(() {
        _followersList = followers;
      });
    } catch (e) {
      // ignore: avoid_print
      print('Error loading followers: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
            
            // Followers List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _followersList.isEmpty
                      ? _buildEmptyState()
                      : _buildFollowersList(),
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
            'Followers',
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
              '${_followersList.length}',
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            CupertinoIcons.person_2_fill,
            size: 64,
            color: Colors.white30,
          ),
          SizedBox(height: 16),
          Text(
            'No followers yet',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _followersList.length,
      itemBuilder: (context, index) {
        final user = _followersList[index];
        final bool isFollowing = _followingSet.contains(user['id']);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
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
              
              // Follow/Following Button
              GestureDetector(
                onTap: () => _toggleFollow(user, isFollowing),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isFollowing
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFF00D4FF), Color(0xFF00A8E8)],
                          ),
                    color: isFollowing ? Colors.white.withOpacity(0.1) : null,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isFollowing ? 'Following' : 'Follow back',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleFollow(Map<String, dynamic> user, bool isFollowing) async {
    try {
      final String uid = _auth.currentUser?.uid ?? '';
      if (uid.isEmpty) return;
      
      if (isFollowing) {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('following')
            .doc(user['id'])
            .delete();
        
        setState(() {
          _followingSet.remove(user['id']);
        });
      } else {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('following')
            .doc(user['id'])
            .set({'timestamp': FieldValue.serverTimestamp()});
        
        setState(() {
          _followingSet.add(user['id']);
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error toggling follow: $e');
    }
  }
}
