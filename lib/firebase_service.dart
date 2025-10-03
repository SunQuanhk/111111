// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_xhs/pages/music_page/song_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _songsCollection => _firestore.collection('songs');
  CollectionReference get _artistsCollection => _firestore.collection('artists');
  CollectionReference get _albumsCollection => _firestore.collection('albums');
  CollectionReference get _playlistsCollection => _firestore.collection('playlists');

  /// Get songs by genre
  Stream<List<Song>> getSongsByGenre(String genre) {
    return _songsCollection
        .where('genre', isEqualTo: genre)
        .orderBy('playCount', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get all songs
  Stream<List<Song>> getAllSongs({int limit = 100}) {
    return _songsCollection
        .orderBy('releaseDate', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get trending songs (by play count)
  Stream<List<Song>> getTrendingSongs({int limit = 20}) {
    return _songsCollection
        .orderBy('playCount', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get new releases
  Stream<List<Song>> getNewReleases({int limit = 20}) {
    return _songsCollection
        .orderBy('releaseDate', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get songs by artist ID
  Stream<List<Song>> getSongsByArtist(String artistId) {
    return _songsCollection
        .where('artistId', isEqualTo: artistId)
        .orderBy('releaseDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get songs by album ID
  Stream<List<Song>> getSongsByAlbum(String albumId) {
    return _songsCollection
        .where('albumId', isEqualTo: albumId)
        .orderBy('trackNumber')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get a single song by ID
  Future<Song?> getSongById(String songId) async {
    try {
      final doc = await _songsCollection.doc(songId).get();
      if (doc.exists) {
        return Song.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting song: $e');
      return null;
    }
  }

  /// Search songs by title or artist
  Stream<List<Song>> searchSongs(String query) {
    final lowerQuery = query.toLowerCase();
    return _songsCollection
        .orderBy('title')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .where((song) {
            return song.title.toLowerCase().contains(lowerQuery) ||
                   (song.artistName?.toLowerCase().contains(lowerQuery) ?? false);
          })
          .toList();
    });
  }

  /// Get songs by mood (if you have a mood field)
  Stream<List<Song>> getSongsByMood(String mood) {
    return _songsCollection
        .where('mood', isEqualTo: mood)
        .limit(30)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Get most liked songs
  Stream<List<Song>> getMostLikedSongs({int limit = 20}) {
    return _songsCollection
        .orderBy('likes', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
    });
  }

  /// Increment play count
  Future<void> incrementPlayCount(String songId) async {
    try {
      await _songsCollection.doc(songId).update({
        'playCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing play count: $e');
    }
  }

  /// Like/unlike a song
  Future<void> toggleLike(String songId, bool isLiked) async {
    try {
      await _songsCollection.doc(songId).update({
        'likes': FieldValue.increment(isLiked ? 1 : -1),
      });
    } catch (e) {
      print('Error toggling like: $e');
    }
  }

  /// Add a new song to Firestore
  Future<String?> addSong(Song song) async {
    try {
      final docRef = await _songsCollection.add(song.toMap());
      return docRef.id;
    } catch (e) {
      print('Error adding song: $e');
      return null;
    }
  }

  /// Update song data
  Future<void> updateSong(String songId, Map<String, dynamic> data) async {
    try {
      await _songsCollection.doc(songId).update(data);
    } catch (e) {
      print('Error updating song: $e');
    }
  }

  /// Delete a song
  Future<void> deleteSong(String songId) async {
    try {
      await _songsCollection.doc(songId).delete();
    } catch (e) {
      print('Error deleting song: $e');
    }
  }

  /// Get random songs (for discovery)
  Future<List<Song>> getRandomSongs(int count) async {
    try {
      // Get total count first
      final snapshot = await _songsCollection.limit(1000).get();
      final allSongs = snapshot.docs
          .map((doc) => Song.fromFirestore(doc))
          .toList();
      
      allSongs.shuffle();
      return allSongs.take(count).toList();
    } catch (e) {
      print('Error getting random songs: $e');
      return [];
    }
  }
}