// lib/pages/mine_page/user_profile_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:intl/intl.dart';

// ---- Providers ----
final userProfileProvider = StreamProvider.family<Map<String, dynamic>?, String>((ref, userId) {
  return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .snapshots()
      .map((doc) => doc.exists ? {...doc.data()!, 'id': doc.id} : null);
});

final userPostsProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, userId) {
  return FirebaseFirestore.instance
      .collection('posts')
      .where('authorId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
});

final userCommunitiesProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, userId) {
  return FirebaseFirestore.instance
      .collection('communities')
      .where('members', arrayContains: userId)
      .limit(20)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
});

// =============================
//     W I D G E T   P A G E
// =============================
class UserProfilePage extends ConsumerStatefulWidget {
  /// ถ้า `userId` เป็น null จะแสดงโปรไฟล์ของผู้ใช้ปัจจุบัน
  final String? userId;

  const UserProfilePage({super.key, this.userId});

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  bool _isEditingProfile = false;
  final _bioController = TextEditingController();
  final _displayNameController = TextEditingController();
  File? _newProfileImage;
  bool _isUploading = false;

  String get profileUserId =>
      widget.userId ?? FirebaseAuth.instance.currentUser?.uid ?? '';
  bool get isCurrentUser =>
      profileUserId.isNotEmpty &&
      profileUserId == FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bioController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (image != null) {
      setState(() {
        _newProfileImage = File(image.path);
      });
    }
  }

  Future<String?> _uploadProfileImage(File image) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$uid-$ts.jpg');

      final task = await ref.putFile(image);
      return await task.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading profile image: $e');
      return null;
    }
  }

  Future<void> _updateProfile() async {
    if (!isCurrentUser || profileUserId.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      String? newPhotoUrl;
      if (_newProfileImage != null) {
        newPhotoUrl = await _uploadProfileImage(_newProfileImage!);
      }

      final updates = <String, dynamic>{
        'displayName': _displayNameController.text.trim(),
        'bio': _bioController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (newPhotoUrl != null) updates['photoURL'] = newPhotoUrl;

      await FirebaseFirestore.instance.collection('users').doc(profileUserId).update(updates);

      // Sync ไปที่ Firebase Auth
      final current = FirebaseAuth.instance.currentUser;
      final name = _displayNameController.text.trim();
      if (name.isNotEmpty) await current?.updateDisplayName(name);
      if (newPhotoUrl != null) await current?.updatePhotoURL(newPhotoUrl);

      if (mounted) {
        BotToast.showText(text: 'Profile updated successfully!');
        setState(() {
          _isEditingProfile = false;
          _newProfileImage = null;
        });
      }
    } catch (e) {
      BotToast.showText(text: 'Failed to update profile: $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _followUser() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null || currentUserId == profileUserId) return;

    try {
      final batch = FirebaseFirestore.instance.batch();
      // ⚠️ ถ้า doc ยังไม่ถูกสร้าง ใช้ set(merge:true) จะปลอดภัยกว่า update
      final meRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
      final otherRef = FirebaseFirestore.instance.collection('users').doc(profileUserId);

      batch.set(meRef, {
        'following': FieldValue.arrayUnion([profileUserId]),
        'followingCount': FieldValue.increment(1),
      }, SetOptions(merge: true));

      batch.set(otherRef, {
        'followers': FieldValue.arrayUnion([currentUserId]),
        'followersCount': FieldValue.increment(1),
      }, SetOptions(merge: true));

      await batch.commit();
      BotToast.showText(text: 'Following user!');
    } catch (e) {
      BotToast.showText(text: 'Failed to follow: $e');
    }
  }

  Future<void> _unfollowUser() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null || currentUserId == profileUserId) return;

    try {
      final batch = FirebaseFirestore.instance.batch();
      final meRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
      final otherRef = FirebaseFirestore.instance.collection('users').doc(profileUserId);

      batch.set(meRef, {
        'following': FieldValue.arrayRemove([profileUserId]),
        'followingCount': FieldValue.increment(-1),
      }, SetOptions(merge: true));

      batch.set(otherRef, {
        'followers': FieldValue.arrayRemove([currentUserId]),
        'followersCount': FieldValue.increment(-1),
      }, SetOptions(merge: true));

      await batch.commit();
      BotToast.showText(text: 'Unfollowed user');
    } catch (e) {
      BotToast.showText(text: 'Failed to unfollow: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (profileUserId.isEmpty) {
      return const Scaffold(body: Center(child: Text('No user ID')));
    }

    final profileAsync = ref.watch(userProfileProvider(profileUserId));
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkTheme ? const Color(0xFF0E0E10) : Colors.grey[50],
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('User not found'));
          }

          // เตรียมค่า default ตอนเข้าโหมดแก้ไข
          if (_isEditingProfile && _displayNameController.text.isEmpty) {
            _displayNameController.text = (profile['displayName'] as String?) ?? '';
            _bioController.text = (profile['bio'] as String?) ?? '';
          }

          final followers = (profile['followers'] as List?) ?? const [];
          final isFollowing =
              followers.contains(FirebaseAuth.instance.currentUser?.uid);

          return CustomScrollView(
            slivers: [
              // -------- AppBar / Cover --------
              SliverAppBar(
                expandedHeight: 200.h,
                pinned: true,
                backgroundColor: isDarkTheme ? const Color(0xFF1B1B1F) : Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cover image / gradient
                      if (profile['coverImage'] != null)
                        CachedNetworkImage(
                          imageUrl: profile['coverImage'] as String,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _coverFallback(),
                        )
                      else
                        _coverFallback(),
                      // Overlay gradient
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  if (isCurrentUser)
                    IconButton(
                      icon: Icon(_isEditingProfile ? Icons.close : Icons.edit),
                      onPressed: () {
                        setState(() {
                          _isEditingProfile = !_isEditingProfile;
                          if (!_isEditingProfile) _newProfileImage = null;
                        });
                      },
                    )
                  else
                    PopupMenuButton(
                      icon: const Icon(Icons.more_vert),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          onTap: () => BotToast.showText(text: 'User reported'),
                          child: const Text('Report User'),
                        ),
                        PopupMenuItem(
                          onTap: () => BotToast.showText(text: 'User blocked'),
                          child: const Text('Block User'),
                        ),
                      ],
                    ),
                ],
              ),

              // -------- Profile Info --------
              SliverToBoxAdapter(
                child: Container(
                  color: isDarkTheme ? const Color(0xFF1B1B1F) : Colors.white,
                  child: Column(
                    children: [
                      // Avatar + Stats
                      Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar
                            GestureDetector(
                              onTap: _isEditingProfile ? _pickImage : null,
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 40.r,
                                    backgroundImage: _newProfileImage != null
                                        ? FileImage(_newProfileImage!)
                                        : (profile['photoURL'] != null
                                            ? CachedNetworkImageProvider(profile['photoURL'] as String)
                                            : null) as ImageProvider<Object>?,
                                    child: _newProfileImage == null && profile['photoURL'] == null
                                        ? Text(
                                            ((profile['displayName'] as String?) ?? 'U')
                                                .characters
                                                .first
                                                .toUpperCase(),
                                            style: TextStyle(fontSize: 32.sp),
                                          )
                                        : null,
                                  ),
                                  if (_isEditingProfile)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: EdgeInsets.all(4.w),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.camera_alt, size: 16.sp, color: Colors.white),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16.w),

                            // Stats
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildStatColumn('Posts', (profile['postsCount'] as int?) ?? 0),
                                  _buildStatColumn('Followers', (profile['followersCount'] as int?) ?? 0),
                                  _buildStatColumn('Following', (profile['followingCount'] as int?) ?? 0),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Name & Bio + Actions
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_isEditingProfile)
                              TextField(
                                controller: _displayNameController,
                                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                                decoration: const InputDecoration(
                                  labelText: 'Display Name',
                                  border: OutlineInputBorder(),
                                ),
                              )
                            else
                              Text(
                                (profile['displayName'] as String?) ?? 'Anonymous User',
                                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                              ),
                            SizedBox(height: 8.h),

                            if (_isEditingProfile)
                              TextField(
                                controller: _bioController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Bio',
                                  border: OutlineInputBorder(),
                                ),
                              )
                            else if ((profile['bio'] as String?)?.isNotEmpty == true)
                              Text(
                                profile['bio'] as String,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),

                            SizedBox(height: 12.h),

                            if (_isEditingProfile)
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isUploading ? null : _updateProfile,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context).colorScheme.primary,
                                      ),
                                      child: _isUploading
                                          ? SizedBox(
                                              height: 20.h,
                                              width: 20.w,
                                              child: const CircularProgressIndicator(
                                                  strokeWidth: 2, color: Colors.white),
                                            )
                                          : const Text('Save Changes'),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _isUploading
                                          ? null
                                          : () {
                                              setState(() {
                                                _isEditingProfile = false;
                                                _newProfileImage = null;
                                              });
                                            },
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                ],
                              )
                            else if (!isCurrentUser)
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: isFollowing ? _unfollowUser : _followUser,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isFollowing
                                            ? Colors.grey
                                            : Theme.of(context).colorScheme.primary,
                                      ),
                                      child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => BotToast.showText(text: 'Chat feature coming soon!'),
                                      child: const Text('Message'),
                                    ),
                                  ),
                                ],
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => Get.toNamed('/settings'),
                                  child: const Text('Settings'),
                                ),
                              ),

                            SizedBox(height: 12.h),

                            // Member since
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 14.sp,
                                    color: isDarkTheme ? Colors.grey[400] : Colors.grey[600]),
                                SizedBox(width: 4.w),
                                Text(
                                  'Member since ${_formatDate(profile['createdAt'])}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Tab bar
                      Container(
                        decoration: BoxDecoration(
                          color: isDarkTheme ? const Color(0xFF1B1B1F) : Colors.white,
                          border: Border(
                            top: BorderSide(
                              color: isDarkTheme ? Colors.grey[800]! : Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          labelColor: Theme.of(context).colorScheme.primary,
                          unselectedLabelColor:
                              isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                          indicatorColor: Theme.of(context).colorScheme.primary,
                          tabs: [
                            Tab(icon: Icon(Icons.grid_on, size: 20.sp)),
                            Tab(icon: Icon(Icons.bookmark_border, size: 20.sp)),
                            Tab(icon: Icon(Icons.group, size: 20.sp)),
                            Tab(icon: Icon(Icons.emoji_events, size: 20.sp)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // -------- Tab content --------
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPostsGrid(ref, isDarkTheme),
                    _buildSavedPosts(ref, isDarkTheme),
                    _buildCommunities(ref, isDarkTheme),
                    _buildAchievements(profile, isDarkTheme),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error loading profile: $error')),
      ),
    );
  }

  Widget _coverFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Colors.purple.shade300, Colors.purple.shade600],
        ),
      ),
    );
  }

  // ---------- subviews ----------
  Widget _buildStatColumn(String label, int count) {
    return Column(
      children: [
        Text(_formatCount(count), style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        SizedBox(height: 4.h),
        Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildPostsGrid(WidgetRef ref, bool isDarkTheme) {
    final postsAsync = ref.watch(userPostsProvider(profileUserId));
    return postsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return _emptyHint(Icons.photo_library, 'No posts yet', isDarkTheme);
        }
        return GridView.builder(
          padding: EdgeInsets.all(2.w),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2,
          ),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            final images = (post['images'] as List?) ?? const [];
            final firstImage = images.isNotEmpty ? images.first as String : null;
            final text = (post['content'] as String?) ?? (post['text'] as String?) ?? '';

            return GestureDetector(
              onTap: () => Get.toNamed('/post/${post['id']}'),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkTheme ? Colors.grey[900] : Colors.grey[200],
                  image: firstImage != null
                      ? DecorationImage(image: CachedNetworkImageProvider(firstImage), fit: BoxFit.cover)
                      : null,
                ),
                child: firstImage == null
                    ? Center(
                        child: Text(
                          text,
                          style: TextStyle(fontSize: 12.sp),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    : Stack(
                        children: [
                          if (images.length > 1)
                            Positioned(
                              top: 8, right: 8,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: Colors.black54, borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.collections, color: Colors.white, size: 12.sp),
                                    SizedBox(width: 4.w),
                                    Text('${images.length}',
                                        style: TextStyle(color: Colors.white, fontSize: 12.sp)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error loading posts: $error')),
    );
  }

  Widget _buildSavedPosts(WidgetRef ref, bool isDarkTheme) {
    return _emptyHint(Icons.bookmark_border, 'Saved posts will appear here', isDarkTheme);
  }

  Widget _buildCommunities(WidgetRef ref, bool isDarkTheme) {
    final communitiesAsync = ref.watch(userCommunitiesProvider(profileUserId));
    return communitiesAsync.when(
      data: (communities) {
        if (communities.isEmpty) {
          return _emptyHint(Icons.group, 'Not a member of any communities yet', isDarkTheme);
        }
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: communities.length,
          itemBuilder: (context, index) {
            final c = communities[index];
            final imageUrl = c['imageUrl'] as String?;
            final name = (c['name'] as String?) ?? 'Unknown Community';
            final membersCount = (c['membersCount'] as int?) ?? 0;

            return Card(
              margin: EdgeInsets.only(bottom: 12.h),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: imageUrl != null ? CachedNetworkImageProvider(imageUrl) : null,
                  child: imageUrl == null ? Text(name.characters.first.toUpperCase()) : null,
                ),
                title: Text(name),
                subtitle: Text('$membersCount members'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.toNamed('/community/${c['id']}'),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error loading communities: $error')),
    );
  }

  Widget _buildAchievements(Map<String, dynamic> profile, bool isDarkTheme) {
    final achievements = [
      {
        'icon': Icons.celebration,
        'title': 'Early Adopter',
        'description': 'Joined in the first year',
        'unlocked': true,
      },
      {
        'icon': Icons.article,
        'title': 'Content Creator',
        'description': 'Posted 10+ times',
        'unlocked': ((profile['postsCount'] as int?) ?? 0) >= 10,
      },
      {
        'icon': Icons.favorite,
        'title': 'Well Liked',
        'description': 'Received 100+ likes',
        'unlocked': ((profile['totalLikes'] as int?) ?? 0) >= 100,
      },
      {
        'icon': Icons.people,
        'title': 'Community Leader',
        'description': 'Created a community',
        'unlocked': profile['createdCommunities'] != null,
      },
      {
        'icon': Icons.star,
        'title': 'Rising Star',
        'description': '50+ followers',
        'unlocked': ((profile['followersCount'] as int?) ?? 0) >= 50,
      },
    ];

    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12.w, mainAxisSpacing: 12.h, childAspectRatio: 1.2,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final a = achievements[index];
        final isUnlocked = a['unlocked'] as bool;

        return Card(
          elevation: isUnlocked ? 2 : 0,
          color: isUnlocked
              ? (isDarkTheme ? const Color(0xFF2A2A2E) : Colors.white)
              : (isDarkTheme ? const Color(0xFF1A1A1E) : Colors.grey[100]),
          child: InkWell(
            onTap: isUnlocked ? () => BotToast.showText(text: a['title'] as String) : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    a['icon'] as IconData,
                    size: 32.sp,
                    color: isUnlocked ? Theme.of(context).colorScheme.primary : Colors.grey[400],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    a['title'] as String,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: isUnlocked ? null : Colors.grey[400],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    a['description'] as String,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: isUnlocked
                          ? (isDarkTheme ? Colors.grey[400] : Colors.grey[600])
                          : Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------- utils ----------
  String _formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat('MMMM yyyy').format(timestamp.toDate());
    }
    return 'Unknown';
    // ถ้ามีชนิดอื่นเพิ่ม เช่น String/DateTime ค่อยรองรับเพิ่ม
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  Widget _emptyHint(IconData icon, String text, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48.sp, color: Colors.grey[400]),
          SizedBox(height: 16.h),
          Text(text, style: TextStyle(fontSize: 16.sp, color: Colors.grey[600])),
        ],
      ),
    );
  }
}
