// lib/pages/mine_page/mine_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

// Import sub-pages
import 'navigation_drawer_page.dart';
import 'edit_profile_page.dart';
import 'settings_page.dart';
import 'market_page.dart';
import 'orders_page.dart';
import 'shopping_cart_page.dart';
import 'following_page.dart';
import 'followers_page.dart';
import 'share_profile_page.dart';
import 'create_post_page.dart';
import 'qr_scanner_page.dart';

class MinePage extends StatefulWidget {
  final bool isOwnProfile;
  final String? userId;

  const MinePage({
    Key? key,
    this.isOwnProfile = true,
    this.userId,
  }) : super(key: key);

  @override
  _MinePageState createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  late AnimationController _fadeController;
  late AnimationController _scaleController;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;
  bool _isFollowing = false;
  int _currentBannerIndex = 0;

  Map<String, dynamic> _userData = {
    'name': 'kheshigten',
    'userId': '94115180391',
    'bio': '666666666666666666666',
    'profileImageUrl': '',
    'bannerImageUrl': '',
    'following': 3,
    'followers': 1,
    'likes': 0,
    'saves': 0,
    'publicPosts': 0,
    'privatePosts': 0,
    'collections': 0,
    'level': 7,
    'age': 20,
    'location': 'Hong Kong, China',
  };

  List<dynamic> _posts = [];
  List<dynamic> _savedPosts = [];
  List<dynamic> _likedPosts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _loadUserData();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      String uid = widget.userId ?? _auth.currentUser?.uid ?? '';
      if (uid.isEmpty) return;

      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        setState(() {
          _userData = userDoc.data() as Map<String, dynamic>;
          _isLoading = false;
        });

        _loadPosts();

        if (!widget.isOwnProfile) {
          _checkFollowStatus();
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error loading user data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPosts() async {
    try {
      String uid = widget.userId ?? _auth.currentUser?.uid ?? '';

      QuerySnapshot postsSnapshot = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _posts = postsSnapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
            .toList();
      });
    } catch (e) {
      print('Error loading posts: $e');
    }
  }

  Future<void> _checkFollowStatus() async {
    try {
      String currentUid = _auth.currentUser?.uid ?? '';
      String targetUid = widget.userId ?? '';

      DocumentSnapshot followDoc = await _firestore
          .collection('users')
          .doc(currentUid)
          .collection('following')
          .doc(targetUid)
          .get();

      setState(() {
        _isFollowing = followDoc.exists;
      });
    } catch (e) {
      print('Error checking follow status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _buildTheme(),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFF000000),
        drawer: widget.isOwnProfile
            ? Drawer(child: NavigationDrawerPage())
            : null,
        body: _isLoading ? _buildLoadingState() : _buildContent(),
        floatingActionButton: widget.isOwnProfile ? _buildFAB() : null,
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFFFF2442),
      scaffoldBackgroundColor: const Color(0xFF000000),
      fontFamily: 'SF Pro Display',
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFFF2442),
        secondary: Color(0xFFFFD700),
        surface: Color(0xFF1A1A1A),
        background: Color(0xFF000000),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      color: Colors.black,
      child: Shimmer.fromColors(
        baseColor: Colors.grey[900]!,
        highlightColor: Colors.grey[800]!,
        child: Column(
          children: [
            Container(height: 380, color: Colors.white),
            const SizedBox(height: 20),
            Container(
                height: 80,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 380,
          floating: false,
          pinned: true,
          stretch: true,
          backgroundColor: Colors.black,
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.blurBackground,
            ],
            background: _buildHeader(),
          ),
          leading: IconButton(
            icon: Icon(
              widget.isOwnProfile ? Icons.menu : Icons.arrow_back_ios,
              color: Colors.white,
            ),
            onPressed: () {
              if (widget.isOwnProfile) {
                _scaffoldKey.currentState?.openDrawer();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(CupertinoIcons.qrcode_viewfinder,
                  color: Colors.white),
              onPressed: _openQRScanner,
            ),
            IconButton(
              icon: const Icon(CupertinoIcons.share, color: Colors.white),
              onPressed: _shareProfile,
            ),
          ],
        ),
        SliverToBoxAdapter(child: _buildStatsAndActions()),
        if (widget.isOwnProfile)
          SliverToBoxAdapter(child: _buildQuickActions()),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverTabBarDelegate(
            _buildTabBar(),
          ),
        ),
        SliverFillRemaining(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildNotesTab(),
              _buildSavedTab(),
              _buildLikedTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background Image
        Container(
          decoration: BoxDecoration(
            image: _userData['bannerImageUrl']?.isNotEmpty == true
                ? DecorationImage(
                    image: CachedNetworkImageProvider(
                        _userData['bannerImageUrl']),
                    fit: BoxFit.cover,
                  )
                : const DecorationImage(
                    image: NetworkImage(
                        'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800'),
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.8),
              ],
              stops: const [0.4, 0.7, 1.0],
            ),
          ),
        ),
        // Content
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          top: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Image and VIP Badge
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _userData['profileImageUrl']?.isNotEmpty == true
                              ? CachedNetworkImage(
                                  imageUrl: _userData['profileImageUrl'],
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[800],
                                    child: Icon(Icons.person,
                                        size: 40, color: Colors.grey[600]),
                                  ),
                                )
                              : Container(
                                  color: Colors.grey[800],
                                  child: Icon(Icons.person,
                                      size: 40, color: Colors.grey[600]),
                                ),
                        ),
                      ),
                      if (widget.isOwnProfile)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: GestureDetector(
                            onTap: _changeAvatar,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.add,
                                  color: Colors.black, size: 16),
                            ),
                          ),
                        ),
                      // VIP Badge
                      Positioned(
                        top: -5,
                        left: -5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'VIP',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Level
                  Text(
                    '${_userData['level'] ?? 7}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // User ID
              GestureDetector(
                onTap: _copyUserId,
                child: Row(
                  children: [
                    Text(
                      'ID: ${_userData['userId'] ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      CupertinoIcons.doc_on_clipboard,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Location
              Row(
                children: [
                  Text(
                    'IP Address: ${_userData['location'] ?? 'Unknown'}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    CupertinoIcons.info_circle,
                    color: Colors.white70,
                    size: 14,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Dots Indicator
              Row(
                children: List.generate(
                  3,
                  (index) => Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentBannerIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Age Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Age ${_userData['age'] ?? 20}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsAndActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatItem(
                count: _userData['following'] ?? 0,
                label: 'Following',
                onTap: _navigateToFollowing,
              ),
              const SizedBox(width: 60),
              _buildStatItem(
                count: _userData['followers'] ?? 0,
                label: 'Followers',
                onTap: _navigateToFollowers,
              ),
              const SizedBox(width: 60),
              _buildStatItem(
                count: (_userData['likes'] ?? 0) + (_userData['saves'] ?? 0),
                label: 'Likes&Col',
                onTap: null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required int count,
    required String label,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (widget.isOwnProfile) {
      return Row(
        children: [
          Expanded(
            child: _buildOutlineButton(
              text: 'Edit Profile',
              onPressed: _editProfile,
            ),
          ),
          const SizedBox(width: 12),
          _buildIconButton(
            icon: Icons.settings_outlined,
            onPressed: _openSettings,
          ),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: _isFollowing
                ? _buildOutlineButton(
                    text: 'Following',
                    onPressed: _toggleFollow,
                  )
                : _buildFilledButton(
                    text: 'Follow',
                    onPressed: _toggleFollow,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildOutlineButton(
              text: 'Message',
              onPressed: _sendMessage,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _buildActionCard(
              title: 'Shop',
              subtitle: 'Friendly goods...',
              icon: CupertinoIcons.bag_fill,
              onTap: _navigateToMarket,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              title: 'Orders',
              subtitle: 'Check my orde...',
              icon: CupertinoIcons.doc_text_fill,
              onTap: _navigateToOrders,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              title: 'Cart',
              subtitle: '0 items',
              icon: CupertinoIcons.cart_fill,
              onTap: _navigateToCart,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 24),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: const Color(0xFFFF2442),
                  indicatorWeight: 2,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey[600],
                  labelStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Notes'),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CupertinoIcons.lock_fill, size: 14),
                          SizedBox(width: 4),
                          Text('Saves'),
                        ],
                      ),
                    ),
                    Tab(text: 'Likes'),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.search, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
          // Sub stats
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(width: 20),
                _buildSubStat('Public', _userData['publicPosts'] ?? 0),
                const SizedBox(width: 40),
                Row(
                  children: [
                    const Icon(CupertinoIcons.lock_fill,
                        size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    _buildSubStat('Private', _userData['privatePosts'] ?? 0),
                  ],
                ),
                const SizedBox(width: 40),
                _buildSubStat('Albums', _userData['collections'] ?? 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    return Container(
      color: Colors.black,
      child: _posts.isEmpty
          ? _buildEmptyState()
          : _buildPostsGrid(),
    );
  }

  Widget _buildSavedTab() {
    return Container(
      color: Colors.black,
      child: _savedPosts.isEmpty
          ? _buildEmptyState()
          : _buildPostsGrid(posts: _savedPosts),
    );
  }

  Widget _buildLikedTab() {
    return Container(
      color: Colors.black,
      child: _likedPosts.isEmpty
          ? _buildEmptyState()
          : _buildPostsGrid(posts: _likedPosts),
    );
  }

  Widget _buildSubStat(String label, int count) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        const SizedBox(width: 6),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.photo_on_rectangle,
              size: 80, color: Colors.grey[800]),
          const SizedBox(height: 20),
          Text(
            'Clear Live Photos in music album',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[800]!, width: 1.5),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Text(
              'Post',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsGrid({List<dynamic>? posts}) {
    final displayPosts = posts ?? _posts;
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: displayPosts.length,
      itemBuilder: (context, index) {
        final post = displayPosts[index];
        return GestureDetector(
          onTap: () => _viewPost(post),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: CachedNetworkImageProvider(post['thumbnail'] ?? ''),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                if (post['type'] == 'video')
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(
                      CupertinoIcons.play_circle_fill,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: _createPost,
      backgroundColor: const Color(0xFFFF2442),
      child: const Icon(Icons.add, color: Colors.white, size: 28),
      elevation: 8,
    );
  }

  Widget _buildFilledButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFF2442),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutlineButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[700]!, width: 1.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[700]!, width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(22),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Future<void> _changeAvatar() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      try {
        String uid = _auth.currentUser?.uid ?? '';
        Reference ref = _storage.ref().child('avatars/$uid.jpg');
        await ref.putFile(File(image.path));
        String downloadUrl = await ref.getDownloadURL();

        await _firestore.collection('users').doc(uid).update({
          'profileImageUrl': downloadUrl,
        });

        setState(() {
          _userData['profileImageUrl'] = downloadUrl;
        });
      } catch (e) {
        print('Error uploading avatar: $e');
      }
    }
  }

  void _copyUserId() {
    Clipboard.setData(ClipboardData(text: _userData['userId'] ?? ''));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User ID copied'),
        backgroundColor: Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _toggleFollow() async {
    try {
      String currentUid = _auth.currentUser?.uid ?? '';
      String targetUid = widget.userId ?? '';

      if (_isFollowing) {
        await _firestore
            .collection('users')
            .doc(currentUid)
            .collection('following')
            .doc(targetUid)
            .delete();

        await _firestore
            .collection('users')
            .doc(targetUid)
            .update({'followers': FieldValue.increment(-1)});

        await _firestore
            .collection('users')
            .doc(currentUid)
            .update({'following': FieldValue.increment(-1)});
      } else {
        await _firestore
            .collection('users')
            .doc(currentUid)
            .collection('following')
            .doc(targetUid)
            .set({'timestamp': FieldValue.serverTimestamp()});

        await _firestore
            .collection('users')
            .doc(targetUid)
            .update({'followers': FieldValue.increment(1)});

        await _firestore
            .collection('users')
            .doc(currentUid)
            .update({'following': FieldValue.increment(1)});
      }

      setState(() {
        _isFollowing = !_isFollowing;
      });
    } catch (e) {
      print('Error toggling follow: $e');
    }
  }

  void _sendMessage() {}
  
  void _createPost() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const CreatePostPage()),
    );
  }

  void _viewPost(Map<String, dynamic> post) {}

  void _openQRScanner() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const QRScannerPage()),
    );
  }

  void _shareProfile() {
    Navigator.push(
      context,
      CupertinoPageRoute(
          builder: (_) => ShareProfilePage(userData: _userData)),
    );
  }

  void _editProfile() {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => EditProfilePage(
          userData: _userData,
          onSave: (updatedData) {
            setState(() {
              _userData = updatedData as Map<String, dynamic>;
            });
          },
          profile: null,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const SettingsPage()),
    );
  }

  void _navigateToFollowing() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const FollowingPage()),
    );
  }

  void _navigateToFollowers() {
    Navigator.push(
        context, CupertinoPageRoute(builder: (_) => const FollowersPage()));
  }

  void _navigateToMarket() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const MarketPage()),
    );
  }

  void _navigateToOrders() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const OrdersPage()),
    );
  }

  void _navigateToCart() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const ShoppingCartPage()),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => 108;

  @override
  double get maxExtent => 108;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return tabBar;
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}