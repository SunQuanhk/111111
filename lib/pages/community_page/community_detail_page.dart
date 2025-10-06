import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'community.dart';
import 'post.dart';
import 'post_card.dart';
import 'community_management_dialog.dart';
import 'providers.dart';

class CommunityDetailPage extends ConsumerStatefulWidget {
  final Community community;

  const CommunityDetailPage({super.key, required this.community});

  @override
  ConsumerState<CommunityDetailPage> createState() => _CommunityDetailPageState();
}

class _CommunityDetailPageState extends ConsumerState<CommunityDetailPage> {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  
  List<Post> _posts = [];
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _hasMore = true;
  File? _selectedImage;
  double _uploadProgress = 0.0;
  String? _userRole;
  bool _isCreatingPost = false;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _checkUserRole();
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _checkUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final roleDoc = await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('roles')
          .doc(user.uid)
          .get();

      if (!mounted) return;
      setState(() {
        _userRole = roleDoc.exists ? (roleDoc.data()?['role'] as String?) : null;
      });
    } catch (e) {
      print('Error checking user role: $e');
    }
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMorePosts();
    }
  }

  Future<void> _loadPosts() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      Query query = FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(20);

      final snapshot = await query.get();

      if (!mounted) return;
      setState(() {
        _posts = snapshot.docs.map((doc) => Post.fromFirestore(doc)).toList();
        _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
        _hasMore = snapshot.docs.length == 20;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading posts: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading posts: $e')),
      );
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isLoading || !_hasMore || _lastDocument == null) return;
    setState(() => _isLoading = true);

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastDocument!)
          .limit(20)
          .get();

      if (!mounted) return;
      setState(() {
        _posts.addAll(snapshot.docs.map((doc) => Post.fromFirestore(doc)));
        _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
        _hasMore = snapshot.docs.length == 20;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading more posts: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        if (!mounted) return;
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return null;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance
          .ref()
          .child('postImages/${widget.community.id}/${user.uid}/$fileName');

      final uploadTask = ref.putFile(_selectedImage!);

      final sub = uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        if (!mounted) return;
        final total = snapshot.totalBytes;
        final transferred = snapshot.bytesTransferred;
        setState(() {
          _uploadProgress = total > 0 ? transferred / total : 0.0;
        });
      });

      try {
        final snapshot = await uploadTask;
        return await snapshot.ref.getDownloadURL();
      } finally {
        await sub.cancel();
      }
    } catch (e) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
      return null;
    }
  }

  Future<void> _createPost() async {
    if (_postController.text.trim().isEmpty && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter text or select an image')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to post')),
      );
      return;
    }

    if (_isCreatingPost) return;

    setState(() => _isCreatingPost = true);

    try {
      String? imageUrl;
      if (_selectedImage != null) {
        imageUrl = await _uploadImage();
        if (imageUrl == null && _selectedImage != null) {
          // Upload failed
          if (!mounted) return;
          setState(() => _isCreatingPost = false);
          return;
        }
      }

      await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('posts')
          .add({
        'authorId': user.uid,
        'text': _postController.text.trim(),
        'images': imageUrl != null ? [imageUrl] : [],
        'likes': 0,
        'comments': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      setState(() {
        _postController.clear();
        _selectedImage = null;
        _uploadProgress = 0.0;
        _isCreatingPost = false;
      });

      await _loadPosts();
    } catch (e) {
      print('Error creating post: $e');
      if (!mounted) return;
      setState(() => _isCreatingPost = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating post: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _updateHeadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Only owners/mods can update head image
    if (_userRole != 'owner' && _userRole != 'mod') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only owners and mods can update the head image')),
      );
      return;
    }

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (pickedFile == null) return;

      final file = File(pickedFile.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance
          .ref()
          .child('communityHeads/${widget.community.id}/$fileName');

      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      final imageUrl = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .update({'headImageUrl': imageUrl});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Head image updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating head image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isOwnerOrMod = _userRole == 'owner' || _userRole == 'mod';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.community.title),
        actions: [
          // Search in community
          SizedBox(
            width: 200,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search in community',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onSubmitted: (_) => _loadPosts(),
            ),
          ),
          if (isOwnerOrMod) ...[
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => CommunityManagementDialog(
                    community: widget.community,
                    userRole: _userRole!,
                  ),
                );
              },
              tooltip: 'Manage Community',
            ),
            IconButton(
              icon: const Icon(Icons.image),
              onPressed: _updateHeadImage,
              tooltip: 'Update head image',
            ),
          ],
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Post Composer
          if (user != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _postController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: "What's on your mind?",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.photo),
                            onPressed: _isCreatingPost ? null : _pickImage,
                          ),
                          ElevatedButton(
                            onPressed: _isCreatingPost ? null : _createPost,
                            child: _isCreatingPost
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Post'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_selectedImage != null)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      height: 100,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _selectedImage!,
                              height: 100,
                              width: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.red,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close, size: 16),
                                color: Colors.white,
                                onPressed: _isCreatingPost
                                    ? null
                                    : () {
                                        setState(() => _selectedImage = null);
                                      },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_uploadProgress > 0 && _uploadProgress < 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        children: [
                          LinearProgressIndicator(value: _uploadProgress),
                          const SizedBox(height: 4),
                          Text(
                            'Uploading: ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          // Posts List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadPosts,
              child: _posts.isEmpty && !_isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.post_add,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No posts yet',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Be the first to post!',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[500],
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: _posts.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _posts.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return PostCard(
                          post: _posts[index],
                          communityId: widget.community.id,
                          isOwnerOrMod: isOwnerOrMod,
                          onDeleted: () {
                            setState(() => _posts.removeAt(index));
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _postController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}