// lib/pages/music_page/models/playlist_model.dart

class Playlist {
  final String id;
  final String title;
  final String ownerId;
  final String coverUrl;
  final List<String> songs;
  final int likes;
  final double hotScore;
  final double trend;
  final DateTime createdAt;
  final String? description;
  final bool isPublic;
  final List<String>? tags;

  Playlist({
    required this.id,
    required this.title,
    required this.ownerId,
    required this.coverUrl,
    required this.songs,
    required this.likes,
    required this.hotScore,
    required this.trend,
    required this.createdAt,
    this.description,
    this.isPublic = true,
    this.tags,
  });

  factory Playlist.fromFirestore(Map<String, dynamic> data, String id) {
    return Playlist(
      id: id,
      title: data['title'] ?? '',
      ownerId: data['ownerId'] ?? '',
      coverUrl: data['coverUrl'] ?? '',
      songs: List<String>.from(data['songs'] ?? []),
      likes: data['likes'] ?? 0,
      hotScore: (data['hotScore'] ?? 0).toDouble(),
      trend: (data['trend'] ?? 0).toDouble(),
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      description: data['description'],
      isPublic: data['isPublic'] ?? true,
      tags: data['tags'] != null ? List<String>.from(data['tags']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'ownerId': ownerId,
      'coverUrl': coverUrl,
      'songs': songs,
      'likes': likes,
      'hotScore': hotScore,
      'trend': trend,
      'createdAt': createdAt,
      'description': description,
      'isPublic': isPublic,
      'tags': tags,
    };
  }

  int get songCount => songs.length;

  String get formattedLikes {
    if (likes < 1000) return likes.toString();
    if (likes < 1000000) return '${(likes / 1000).toStringAsFixed(1)}K';
    return '${(likes / 1000000).toStringAsFixed(1)}M';
  }

  String get formattedDuration {
    // This would calculate total duration if we had song durations
    final totalMinutes = songCount * 3; // Assuming average 3 minutes per song
    if (totalMinutes < 60) return '$totalMinutes min';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours}h ${minutes}m';
  }
}