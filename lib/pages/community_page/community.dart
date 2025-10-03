import 'package:cloud_firestore/cloud_firestore.dart';

class Community {
  final String id;
  final String title;
  final String description;
  final String authorId;
  final String headImageUrl;
  final int members;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Community({
    required this.id,
    required this.title,
    required this.description,
    required this.authorId,
    required this.headImageUrl,
    required this.members,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Community.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Community(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      authorId: (data['authorId'] ?? '') as String,
      headImageUrl: (data['headImageUrl'] ?? '') as String,
      members: (data['members'] ?? 0) as int,
      isActive: (data['isActive'] ?? true) as bool,
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: (data['updatedAt'] is Timestamp)
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'authorId': authorId,
      'headImageUrl': headImageUrl,
      'members': members,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
