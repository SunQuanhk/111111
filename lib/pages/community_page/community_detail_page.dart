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
// ❌ Removed: import '../l10n/app_localizations.dart';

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

    final roleDoc = await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.community.id)
        .collection('roles')
        .doc(user.uid)
        .get();

    if (!mounted) return;
    setState(() {
      final data = roleDoc.data();
setState(() {
  _userRole = roleDoc.exists ? (data?['role'] as String?) : null;
});

    });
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

    Query query = FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.community.id)
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(20);

    // NOTE: add search logic if needed (simple contains search is not efficient).

    final snapshot = await query.get();

    if (!mounted) return;
    setState(() {
      _posts = snapshot.docs.map((doc) => Post.fromFirestore(doc)).toList();
      _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      _hasMore = snapshot.docs.length == 20;
      _isLoading = false;
    });
  }

  Future<void> _loadMorePosts() async {
    if (_isLoading || !_hasMore || _lastDocument == null) return;
    setState(() => _isLoading = true);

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
  }

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (!mounted) return;
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return null;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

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
  }

  Future<void> _createPost() async {
    if (_postController.text.trim().isEmpty && _selectedImage == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? imageUrl;
    if (_selectedImage != null) {
      imageUrl = await _uploadImage();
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
    setState(() {
      _postController.clear();
      _selectedImage = null;
      _uploadProgress = 0.0;
    });

    _loadPosts();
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

    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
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
      const SnackBar(content: Text('Head image updated successfully')),
    );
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
                    userRole: _userRole!, // safe because shown only if owner/mod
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
                            onPressed: _pickImage,
                          ),
                          ElevatedButton(
                            onPressed: _createPost,
                            child: const Text('Post'),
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
                                onPressed: () {
                                  setState(() => _selectedImage = null);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_uploadProgress > 0 && _uploadProgress < 1)
                    LinearProgressIndicator(value: _uploadProgress),
                ],
              ),
            ),
          // Posts List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadPosts,
              child: ListView.builder(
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
