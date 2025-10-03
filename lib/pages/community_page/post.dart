import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String authorId;
  final String text;
  final List<String> images;
  final int likes;
  final int comments;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.authorId,
    required this.text,
    required this.images,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory Post.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Post(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      text: data['text'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      likes: data['likes'] ?? 0,
      comments: data['comments'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
