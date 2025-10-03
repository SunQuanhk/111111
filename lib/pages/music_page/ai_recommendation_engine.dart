// lib/services/ai/ai_recommendation_engine.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;

class AIRecommendationEngine {
  static final AIRecommendationEngine _instance = AIRecommendationEngine._internal();
  factory AIRecommendationEngine() => _instance;
  AIRecommendationEngine._internal();
  
  Interpreter? _interpreter;
  Map<String, dynamic> _userProfile = {};
  List<String> _listeningHistory = [];
  Map<String, double> _genrePreferences = {};
  Map<String, double> _artistAffinities = {};
  
  Future<void> initialize() async {
    await _loadModel();
    await _loadUserProfile();
  }
  
  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/music_recommendation.tflite');
    } catch (e) {
      print('Failed to load AI model: $e');
    }
  }
  
  Future<void> _loadUserProfile() async {
    // Load user listening data from Firestore
    final userId = 'current_user_id'; // Get from auth
    
    final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .get();
    
    if (doc.exists) {
      _userProfile = doc.data()!;
      _analyzeListeningPatterns();
    }
  }
  
  void _analyzeListeningPatterns() {
    // Analyze listening history
    final history = _userProfile['listening_history'] as List<dynamic>? ?? [];
    
    for (final item in history) {
      final genre = item['genre'] as String?;
      final artist = item['artist'] as String?;
      final timestamp = item['timestamp'] as Timestamp?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) + 1;
      }
      
      if (artist != null) {
        _artistAffinities[artist] = (_artistAffinities[artist] ?? 0) + 1;
      }
    }
    
    // Normalize scores
    _normalizeScores();
  }
  
  void _normalizeScores() {
    final maxGenreScore = _genrePreferences.values.fold(0.0, math.max);
    final maxArtistScore = _artistAffinities.values.fold(0.0, math.max);
    
    if (maxGenreScore > 0) {
      _genrePreferences.updateAll((key, value) => value / maxGenreScore);
    }
    
    if (maxArtistScore > 0) {
      _artistAffinities.updateAll((key, value) => value / maxArtistScore);
    }
  }
  
  Future<List<MusicRecommendation>> getPersonalizedRecommendations({
    required String context,
    int limit = 20,
  }) async {
    final recommendations = <MusicRecommendation>[];
    
    switch (context) {
      case 'morning':
        recommendations.addAll(await _getMorningRecommendations(limit));
        break;
      case 'workout':
        recommendations.addAll(await _getWorkoutRecommendations(limit));
        break;
      case 'sleep':
        recommendations.addAll(await _getSleepRecommendations(limit));
        break;
      case 'focus':
        recommendations.addAll(await _getFocusRecommendations(limit));
        break;
      case 'party':
        recommendations.addAll(await _getPartyRecommendations(limit));
        break;
      default:
        recommendations.addAll(await _getGeneralRecommendations(limit));
    }
    
    return recommendations;
  }
  
  Future<List<MusicRecommendation>> _getMorningRecommendations(int limit) async {
    // Query for upbeat, energetic songs
    final query = FirebaseFirestore.instance
      .collection('songs')
      .where('energy', isGreaterThan: 0.7)
      .where('valence', isGreaterThan: 0.6)
      .limit(limit);
    
    return _processQuery(query, 'morning');
  }
  
  Future<List<MusicRecommendation>> _getWorkoutRecommendations(int limit) async {
    // Query for high-energy, fast-tempo songs
    final query = FirebaseFirestore.instance
      .collection('songs')
      .where('energy', isGreaterThan: 0.8)
      .where('tempo', isGreaterThan: 120)
      .limit(limit);
    
    return _processQuery(query, 'workout');
  }
  
  Future<List<MusicRecommendation>> _getSleepRecommendations(int limit) async {
    // Query for calm, slow songs
    final query = FirebaseFirestore.instance
      .collection('songs')
      .where('energy', isLessThan: 0.3)
      .where('tempo', isLessThan: 80)
      .limit(limit);
    
    return _processQuery(query, 'sleep');
  }
  
  Future<List<MusicRecommendation>> _getFocusRecommendations(int limit) async {
    // Query for instrumental, ambient music
    final query = FirebaseFirestore.instance
      .collection('songs')
      .where('instrumentalness', isGreaterThan: 0.7)
      .where('energy', isLessThan: 0.5)
      .limit(limit);
    
    return _processQuery(query, 'focus');
  }
  
  Future<List<MusicRecommendation>> _getPartyRecommendations(int limit) async {
    // Query for danceable, popular songs
    final query = FirebaseFirestore.instance
      .collection('songs')
      .where('danceability', isGreaterThan: 0.7)
      .where('popularity', isGreaterThan: 70)
      .limit(limit);
    
    return _processQuery(query, 'party');
  }
  
  Future<List<MusicRecommendation>> _getGeneralRecommendations(int limit) async {
    // Use ML model for general recommendations
    if (_interpreter != null) {
      return _getMLRecommendations(limit);
    }
    
    // Fallback to genre-based recommendations
    return _getGenreBasedRecommendations(limit);
  }
  
  Future<List<MusicRecommendation>> _getMLRecommendations(int limit) async {
    final recommendations = <MusicRecommendation>[];
    
    // Prepare input tensor
    final input = _prepareInputTensor();
    
    // Run inference
    final output = List.filled(100, 0.0).reshape([1, 100]);
    _interpreter!.run(input, output);
    
    // Process output
    final scores = output[0] as List<double>;
    final songIds = await _getSongIdsFromScores(scores, limit);
    
    for (final songId in songIds) {
      final doc = await FirebaseFirestore.instance
        .collection('songs')
        .doc(songId)
        .get();
      
      if (doc.exists) {
        recommendations.add(MusicRecommendation.fromFirestore(doc));
      }
    }
    
    return recommendations;
  }
  
  List<List<double>> _prepareInputTensor() {
    // Create feature vector from user profile
    final features = <double>[
      // Genre preferences (normalized)
      _genrePreferences['pop'] ?? 0,
      _genrePreferences['rock'] ?? 0,
      _genrePreferences['hip_hop'] ?? 0,
      _genrePreferences['electronic'] ?? 0,
      _genrePreferences['jazz'] ?? 0,
      _genrePreferences['classical'] ?? 0,
      _genrePreferences['country'] ?? 0,
      _genrePreferences['latin'] ?? 0,
      
      // Time-based features
      DateTime.now().hour / 24.0,
      DateTime.now().weekday / 7.0,
      
      // User activity features
      _userProfile['total_listening_time'] ?? 0,
      _userProfile['average_session_length'] ?? 0,
      _userProfile['skip_rate'] ?? 0,
      
      // Add more features as needed...
    ];
    
    return [features];
  }
  
  Future<List<String>> _getSongIdsFromScores(List<double> scores, int limit) async {
    // Sort scores and get top song IDs
    final indexed = scores.asMap().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return indexed
      .take(limit)
      .map((e) => 'song_${e.key}')
      .toList();
  }
  
  Future<List<MusicRecommendation>> _getGenreBasedRecommendations(int limit) async {
    final topGenres = _genrePreferences.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final recommendations = <MusicRecommendation>[];
    
    for (final genre in topGenres.take(3)) {
      final query = FirebaseFirestore.instance
        .collection('songs')
        .where('genre', isEqualTo: genre.key)
        .limit(limit ~/ 3);
      
      recommendations.addAll(await _processQuery(query, 'genre'));
    }
    
    return recommendations;
  }
  
  Future<List<MusicRecommendation>> _processQuery(
    Query query,
    String context,
  ) async {
    final snapshot = await query.get();
    
    return snapshot.docs.map((doc) {
      final rec = MusicRecommendation.fromFirestore(doc);
      rec.context = context;
      rec.score = _calculateScore(rec);
      return rec;
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
  }
  
  double _calculateScore(MusicRecommendation rec) {
    double score = 0.0;
    
    // Genre match
    if (_genrePreferences.containsKey(rec.genre)) {
      score += _genrePreferences[rec.genre]! * 0.4;
    }
    
    // Artist match
    if (_artistAffinities.containsKey(rec.artist)) {
      score += _artistAffinities[rec.artist]! * 0.3;
    }
    
    // Popularity factor
    score += (rec.popularity / 100) * 0.2;
    
    // Freshness factor (newer songs get slight boost)
    final daysSinceRelease = DateTime.now().difference(rec.releaseDate).inDays;
    if (daysSinceRelease < 30) {
      score += 0.1;
    }
    
    return score;
  }
  
  // Real-time learning
  void updatePreferences({
    required String action,
    required String songId,
    Map<String, dynamic>? metadata,
  }) {
    switch (action) {
      case 'play':
        _handlePlayAction(songId, metadata);
        break;
      case 'skip':
        _handleSkipAction(songId, metadata);
        break;
      case 'like':
        _handleLikeAction(songId, metadata);
        break;
      case 'dislike':
        _handleDislikeAction(songId, metadata);
        break;
      case 'add_to_playlist':
        _handleAddToPlaylistAction(songId, metadata);
        break;
    }
    
    // Update model periodically
    _updateModel();
  }
  
  void _handlePlayAction(String songId, Map<String, dynamic>? metadata) {
    // Increase affinity for genre and artist
    if (metadata != null) {
      final genre = metadata['genre'] as String?;
      final artist = metadata['artist'] as String?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) + 0.1;
      }
      
      if (artist != null) {
        _artistAffinities[artist] = (_artistAffinities[artist] ?? 0) + 0.1;
      }
    }
  }
  
  void _handleSkipAction(String songId, Map<String, dynamic>? metadata) {
    // Decrease affinity slightly
    if (metadata != null) {
      final genre = metadata['genre'] as String?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) - 0.05;
      }
    }
  }
  
  void _handleLikeAction(String songId, Map<String, dynamic>? metadata) {
    // Strong positive signal
    if (metadata != null) {
      final genre = metadata['genre'] as String?;
      final artist = metadata['artist'] as String?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) + 0.2;
      }
      
      if (artist != null) {
        _artistAffinities[artist] = (_artistAffinities[artist] ?? 0) + 0.2;
      }
    }
  }
  
  void _handleDislikeAction(String songId, Map<String, dynamic>? metadata) {
    // Strong negative signal
    if (metadata != null) {
      final genre = metadata['genre'] as String?;
      final artist = metadata['artist'] as String?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) - 0.2;
      }
      
      if (artist != null) {
        _artistAffinities[artist] = (_artistAffinities[artist] ?? 0) - 0.2;
      }
    }
  }
  
  void _handleAddToPlaylistAction(String songId, Map<String, dynamic>? metadata) {
    // Positive signal
    if (metadata != null) {
      final genre = metadata['genre'] as String?;
      
      if (genre != null) {
        _genrePreferences[genre] = (_genrePreferences[genre] ?? 0) + 0.15;
      }
    }
  }
  
  void _updateModel() {
    // Periodically retrain or fine-tune the model
    // This would typically be done server-side
  }
  
  // Collaborative filtering
  Future<List<MusicRecommendation>> getCollaborativeRecommendations({
    required String userId,
    int limit = 20,
  }) async {
    // Find similar users
    final similarUsers = await _findSimilarUsers(userId);
    
    // Get their top songs
    final recommendations = <MusicRecommendation>[];
    
    for (final similarUser in similarUsers) {
      final songs = await _getUserTopSongs(similarUser, 5);
      recommendations.addAll(songs);
    }
    
    // Remove duplicates and songs user has already heard
    return _filterRecommendations(recommendations, limit);
  }
  
  Future<List<String>> _findSimilarUsers(String userId) async {
    // Find users with similar listening patterns
    // This would typically use a more sophisticated algorithm
    final query = FirebaseFirestore.instance
      .collection('users')
      .where('music_taste_vector', isNotEqualTo: null)
      .limit(10);
    
    final snapshot = await query.get();
    
    return snapshot.docs
      .where((doc) => doc.id != userId)
      .map((doc) => doc.id)
      .toList();
  }
  
  Future<List<MusicRecommendation>> _getUserTopSongs(String userId, int limit) async {
    final query = FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('top_songs')
      .limit(limit);
    
    final snapshot = await query.get();
    
    return snapshot.docs.map((doc) => 
      MusicRecommendation.fromFirestore(doc)
    ).toList();
  }
  
  List<MusicRecommendation> _filterRecommendations(
    List<MusicRecommendation> recommendations,
    int limit,
  ) {
    // Remove duplicates
    final seen = <String>{};
    final filtered = <MusicRecommendation>[];
    
    for (final rec in recommendations) {
      if (!seen.contains(rec.songId) && !_listeningHistory.contains(rec.songId)) {
        seen.add(rec.songId);
        filtered.add(rec);
      }
    }
    
    // Sort by score and limit
    filtered.sort((a, b) => b.score.compareTo(a.score));
    
    return filtered.take(limit).toList();
  }
}

class MusicRecommendation {
  final String songId;
  final String title;
  final String artist;
  final String genre;
  final String? albumArt;
  final int popularity;
  final DateTime releaseDate;
  String? context;
  double score;
  
  MusicRecommendation({
    required this.songId,
    required this.title,
    required this.artist,
    required this.genre,
    this.albumArt,
    required this.popularity,
    required this.releaseDate,
    this.context,
    this.score = 0.0,
  });
  
  factory MusicRecommendation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return MusicRecommendation(
      songId: doc.id,
      title: data['title'] ?? '',
      artist: data['artist'] ?? '',
      genre: data['genre'] ?? '',
      albumArt: data['albumArt'],
      popularity: data['popularity'] ?? 0,
      releaseDate: (data['releaseDate'] as Timestamp).toDate(),
    );
  }
}