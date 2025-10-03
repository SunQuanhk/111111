import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'post.dart';
import 'comment.dart';
import '../l10n/app_localizations.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final String communityId;
  final bool isOwnerOrMod;
  final VoidCallback onDeleted;

  const PostCard({
    super.key,
    required this.post,
    required this.communityId,
    required this.isOwnerOrMod,
    required this.onDeleted,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isLiked = false;
  int _likeCount = 0;
  bool _showComments = false;
  List<Comment> _comments = [];
  final TextEditingController _commentController = TextEditingController();
  Map<String, dynamic>? _authorData;
  bool _isEditing = false;
  final TextEditingController _editController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _likeCount = widget.post.likes;
    _loadAuthorData();
    _checkIfLiked();
    _editController.text = widget.post.text;
  }

  Future<void> _loadAuthorData() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.post.authorId)
        .get();
    if (mounted) {
      setState(() {
        _authorData = doc.data();
      });
    }
  }

  Future<void> _checkIfLiked() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .collection('likes')
        .doc(user.uid)
        .get();

    if (mounted) {
      setState(() {
        _isLiked = doc.exists;
      });
    }
  }

  Future<void> _toggleLike() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final likeRef = FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .collection('likes')
        .doc(user.uid);

    final postRef = FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id);

    if (_isLiked) {
      await likeRef.delete();
      await postRef.update({'likes': FieldValue.increment(-1)});
      setState(() {
        _isLiked = false;
        _likeCount--;
      });
    } else {
      await likeRef.set({'timestamp': FieldValue.serverTimestamp()});
      await postRef.update({'likes': FieldValue.increment(1)});
      setState(() {
        _isLiked = true;
        _likeCount++;
      });
    }
  }

  Future<void> _loadComments() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .get();

    setState(() {
      _comments = snapshot.docs.map((doc) => Comment.fromFirestore(doc)).toList();
    });
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .collection('comments')
        .add({
      'authorId': user.uid,
      'text': _commentController.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .update({'comments': FieldValue.increment(1)});

    _commentController.clear();
    _loadComments();
  }

  Future<void> _updatePost() async {
    if (_editController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Check if user is author or mod/owner
    if (user.uid != widget.post.authorId && !widget.isOwnerOrMod) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .update({
      'text': _editController.text.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    setState(() {
      _isEditing = false;
    });
  }

  Future<void> _deletePost() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Check if user is author or mod/owner
    if (user.uid != widget.post.authorId && !widget.isOwnerOrMod) {
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('posts')
        .doc(widget.post.id)
        .delete();

    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final canEdit = user != null && 
        (user.uid == widget.post.authorId || widget.isOwnerOrMod);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: _authorData?['photoURL'] != null
                      ? CachedNetworkImageProvider(_authorData!['photoURL'])
                      : null,
                  child: _authorData?['photoURL'] == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _authorData?['displayName'] ?? 'Unknown User',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        timeago.format(widget.post.createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (canEdit)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        setState(() => _isEditing = true);
                      } else if (value == 'delete') {
                        _deletePost();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.edit),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Post content
            if (_isEditing)
              Column(
                children: [
                  TextField(
                    controller: _editController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _isEditing = false),
                        child: Text(l10n.cancel),
                      ),
                      ElevatedButton(
                        onPressed: _updatePost,
                        child: Text(l10n.save),
                      ),
                    ],
                  ),
                ],
              )
            else
              Text(widget.post.text),
            // Images
            if (widget.post.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.post.images.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: widget.post.images[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Actions
            Row(
              children: [
                IconButton(
                  icon: Icon(_isLiked ? Icons.favorite : Icons.favorite_border),
                  color: _isLiked ? Colors.red : null,
                  onPressed: _toggleLike,
                ),
                Text('$_likeCount'),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.comment),
                  onPressed: () {
                    setState(() => _showComments = !_showComments);
                    if (_showComments) _loadComments();
                  },
                ),
                Text('${widget.post.comments}'),
              ],
            ),
            // Comments section
            if (_showComments) ...[
              const Divider(),
              ..._comments.map((comment) => CommentWidget(
                comment: comment,
                communityId: widget.communityId,
                postId: widget.post.id,
                isOwnerOrMod: widget.isOwnerOrMod,
                onDeleted: _loadComments,
              )),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: l10n.writeComment,
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _addComment,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _editController.dispose();
    super.dispose();
  }
}

class CommentWidget extends StatelessWidget {
  final Comment comment;
  final String communityId;
  final String postId;
  final bool isOwnerOrMod;
  final VoidCallback onDeleted;

  const CommentWidget({
    super.key,
    required this.comment,
    required this.communityId,
    required this.postId,
    required this.isOwnerOrMod,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final canDelete = user != null && 
        (user.uid == comment.authorId || isOwnerOrMod);

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(comment.authorId)
          .get(),
      builder: (context, snapshot) {
        final userData = snapshot.data?.data() as Map<String, dynamic>?;
        
        return ListTile(
          leading: CircleAvatar(
            radius: 16,
            backgroundImage: userData?['photoURL'] != null
                ? CachedNetworkImageProvider(userData!['photoURL'])
                : null,
            child: userData?['photoURL'] == null
                ? const Icon(Icons.person, size: 16)
                : null,
          ),
          title: Text(userData?['displayName'] ?? 'Unknown'),
          subtitle: Text(comment.text),
          trailing: canDelete
              ? IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('communities')
                        .doc(communityId)
                        .collection('posts')
                        .doc(postId)
                        .collection('comments')
                        .doc(comment.id)
                        .delete();
                    onDeleted();
                  },
                )
              : Text(
                  timeago.format(comment.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
        );
      },
    );
  }
}