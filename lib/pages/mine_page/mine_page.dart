// lib/pages/mine_page/mine_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:ui';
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
  // Controllers
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  late AnimationController _fadeController;
  late AnimationController _scaleController;

  // Firebase
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // State
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;
  bool _isFollowing = false;

  // User data
  Map<String, dynamic> _userData = {
    'name': '...',
    'userId': '...',
    'bio': '',
    'profileImageUrl': '',
    'bannerImageUrl': '',
    'following': 0,
    'followers': 0,
    'likes': 0,
    'saves': 0,
    'publicPosts': 0,
    'privatePosts': 0,
    'collections': 0,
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

        // Load posts
        _loadPosts();

        // Check if following (for other profiles)
        if (!widget.isOwnProfile) {
          _checkFollowStatus();
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error loading user data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPosts() async {
    try {
      String uid = widget.userId ?? _auth.currentUser?.uid ?? '';

      // Load user's posts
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
      // ignore: avoid_print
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
      // ignore: avoid_print
      print('Error checking follow status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _buildTheme(),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFF0A0B14),
        drawer: widget.isOwnProfile
    ? Drawer(
        child: NavigationDrawerPage(), // remove profile:null unless required
      )
    : null,
        body: _isLoading ? _buildLoadingState() : _buildContent(),
        floatingActionButton: widget.isOwnProfile ? _buildFAB() : null,
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF00D4FF),
      scaffoldBackgroundColor: const Color(0xFF0A0B14),
      fontFamily: 'SF Pro Display',
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00D4FF),
        secondary: Color(0xFFFF4B7D),
        surface: Color(0xFF1A1B2E),
        background: Color(0xFF0A0B14),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0B14), Color(0xFF1A1B2E)],
        ),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[800]!,
        highlightColor: Colors.grey[700]!,
        child: Column(
          children: [
            Container(height: 300, color: Colors.white),
            const SizedBox(height: 20),
            Container(
                height: 80,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                color: Colors.white),
            const SizedBox(height: 20),
            Container(
                height: 100,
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
        // Header with banner and profile
        SliverAppBar(
          expandedHeight: 320,
          floating: false,
          pinned: true,
          stretch: true,
          backgroundColor: Colors.transparent,
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.blurBackground,
            ],
            background: _buildHeader(),
          ),
          leading: IconButton(
            icon: Icon(
              widget.isOwnProfile
                  ? Icons.menu_rounded
                  : Icons.arrow_back_ios_rounded,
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
              icon:
                  const Icon(CupertinoIcons.qrcode_viewfinder, color: Colors.white),
              onPressed: _openQRScanner,
            ),
            IconButton(
              icon: const Icon(CupertinoIcons.share, color: Colors.white),
              onPressed: _shareProfile,
            ),
          ],
        ),

        // Stats Row
        SliverToBoxAdapter(
          child: _buildStatsRow(),
        ),

        // Action Buttons
        SliverToBoxAdapter(
          child: _buildActionButtons(),
        ),

        // Quick Actions (Market, Orders, Cart)
        if (widget.isOwnProfile)
          SliverToBoxAdapter(
            child: _buildQuickActions(),
          ),

        // Tabs Header
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverTabBarDelegate(
            TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF00D4FF),
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey[600],
              labelStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(text: '笔记'),
                Tab(text: '收藏'),
                Tab(text: '赞过'),
              ],
            ),
          ),
        ),

        // Tab Content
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
        // Banner Background
        Container(
          height: 320,
          decoration: BoxDecoration(
            image: _userData['bannerImageUrl']?.isNotEmpty == true
                ? DecorationImage(
                    image: CachedNetworkImageProvider(
                        _userData['bannerImageUrl']),
                    fit: BoxFit.cover,
                  )
                : null,
            gradient: _userData['bannerImageUrl']?.isEmpty ?? true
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
        ),

        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                const Color(0xFF0A0B14).withOpacity(0.7),
                const Color(0xFF0A0B14),
              ],
              stops: const [0.3, 0.8, 1.0],
            ),
          ),
        ),

        // Profile Info
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with add button
              Stack(
                children: [
                  Hero(
                    tag: 'profile_avatar',
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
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
                  ),

                  // Emoji status
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFD700),
                        shape: BoxShape.circle,
                      ),
                      child: const Text('😎', style: TextStyle(fontSize: 16)),
                    ),
                  ),

                  // Add/Change button
                  if (widget.isOwnProfile)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _changeAvatar,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD700),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.black, size: 20),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Name
              Text(
                _userData['name'] ?? 'User',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 8),

              // User ID with copy (FROSTED)
              GestureDetector(
                onTap: _copyUserId,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      color: Colors.white.withOpacity(0.1),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '小红书号：${_userData['userId'] ?? ''}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.copy_rounded,
                              size: 14, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bio
              if (_userData['bio']?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                Text(
                  _userData['bio'],
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            count: _userData['following'] ?? 0,
            label: '关注',
            onTap: () => _navigateToFollowing(),
          ),
          _buildDivider(),
          _buildStatItem(
            count: _userData['followers'] ?? 0,
            label: '粉丝',
            onTap: () => _navigateToFollowers(),
          ),
          _buildDivider(),
          _buildStatItem(
            count: (_userData['likes'] ?? 0) + (_userData['saves'] ?? 0),
            label: '获赞与收藏',
            onTap: null,
          ),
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
          const AnimatedDefaultTextStyle(
            duration: Duration(milliseconds: 300),
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            child: SizedBox.shrink(), // placeholder for animation widget tree
          ),
          // Replace with direct Text to actually show number (AnimatedDefaultTextStyle above keeps style anim)
          Text(
            _formatCount(count),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.grey[800],
    );
  }

  Widget _buildActionButtons() {
    if (widget.isOwnProfile) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: _buildGradientButton(
                text: '编辑资料',
                onPressed: _editProfile,
                gradient: const [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
            ),
            const SizedBox(width: 12),
            _buildCircleButton(
              icon: Icons.settings_outlined,
              onPressed: _openSettings,
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: _buildGradientButton(
                text: _isFollowing ? '已关注' : '关注',
                onPressed: _toggleFollow,
                gradient: _isFollowing
                    ? [Colors.grey[700]!, Colors.grey[600]!]
                    : const [Color(0xFF00D4FF), Color(0xFF00A8E8)],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOutlineButton(
                text: '私信',
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionCard(
              title: '市集',
              subtitle: '友好商品友好价',
              icon: CupertinoIcons.bag_fill,
              color: const Color(0xFF667eea),
              onTap: _navigateToMarket,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              title: '订单',
              subtitle: '查看我的订单',
              icon: CupertinoIcons.doc_text_fill,
              color: const Color(0xFF00D4FF),
              onTap: _navigateToOrders,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              title: '购物车',
              subtitle: '查看推荐好物',
              icon: CupertinoIcons.cart_fill,
              color: const Color(0xFFFF4B7D),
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
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.8),
              color.withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    return Container(
      color: const Color(0xFF0A0B14),
      child: Column(
        children: [
          // Sub stats
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSubStat('公开', _userData['publicPosts'] ?? 0),
                _buildSubStat('私密', _userData['privatePosts'] ?? 0),
                _buildSubStat('合集', _userData['collections'] ?? 0),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _posts.isEmpty
                ? _buildEmptyState(
                    icon: CupertinoIcons.photo,
                    title: '相册里的前八张照片',
                    action: '去发布',
                    onAction: _createPost,
                  )
                : _buildPostsGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedTab() {
    return Container(
      color: const Color(0xFF0A0B14),
      child: _savedPosts.isEmpty
          ? _buildEmptyState(
              icon: CupertinoIcons.bookmark,
              title: '暂无收藏',
              action: '去发现',
              onAction: () {},
            )
          : _buildPostsGrid(posts: _savedPosts),
    );
  }

  Widget _buildLikedTab() {
    return Container(
      color: const Color(0xFF0A0B14),
      child: _likedPosts.isEmpty
          ? _buildEmptyState(
              icon: CupertinoIcons.heart,
              title: '暂无点赞',
              action: '去探索',
              onAction: () {},
            )
          : _buildPostsGrid(posts: _likedPosts),
    );
  }

  Widget _buildSubStat(String label, int count) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[500], fontSize: 13),
        ),
        const SizedBox(width: 6),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String action,
    required VoidCallback onAction,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 24),
          _buildGradientButton(
            text: action,
            onPressed: onAction,
            gradient: const [Color(0xFF00D4FF), Color(0xFF00A8E8)],
            padding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
                image:
                    CachedNetworkImageProvider(post['thumbnail'] ?? ''),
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
    return ScaleTransition(
      scale: CurvedAnimation(
        parent: _scaleController..forward(),
        curve: Curves.elasticOut,
      ),
      child: FloatingActionButton(
        onPressed: _createPost,
        backgroundColor: const Color(0xFFFFD700),
        child: const Icon(Icons.add, color: Colors.black, size: 28),
        elevation: 8,
      ),
    );
  }

  Widget _buildGradientButton({
    required String text,
    required VoidCallback onPressed,
    required List<Color> gradient,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(vertical: 12),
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
        border: Border.all(color: Colors.grey[600]!, width: 1),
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

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    // Frosted circular button
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 44,
          height: 44,
          color: Colors.white.withOpacity(0.1),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  // Helper Methods
  String _formatCount(int count) {
    if (count >= 10000) {
      return '${(count / 10000).toStringAsFixed(1)}w';
    }
    return count.toString();
  }

  // Navigation / Actions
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
        // ignore: avoid_print
        print('Error uploading avatar: $e');
      }
    }
  }

  void _copyUserId() {
    Clipboard.setData(ClipboardData(text: _userData['userId'] ?? ''));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('ID已复制'),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _toggleFollow() async {
    try {
      String currentUid = _auth.currentUser?.uid ?? '';
      String targetUid = widget.userId ?? '';

      if (_isFollowing) {
        // Unfollow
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
        // Follow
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
      // ignore: avoid_print
      print('Error toggling follow: $e');
    }
  }

  void _sendMessage() {
    // Navigate to message page
  }

  void _createPost() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const CreatePostPage()),
    );
  }

  void _viewPost(Map<String, dynamic> post) {
    // Navigate to post detail
  }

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
          }, profile: null,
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
    Navigator.push(context, CupertinoPageRoute(builder: (_) => const FollowersPage()));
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

// Custom Sliver Delegate for TabBar
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 16;

  @override
  double get maxExtent => tabBar.preferredSize.height + 16;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFF0A0B14),
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
