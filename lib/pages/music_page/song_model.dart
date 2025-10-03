// lib/pages/music_page/models/song_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Song {
  final String id;
  final String title;
  final String artistId;
  final String albumId;
  final String audioUrl;
  final String coverUrl;
  final int durationMs;
  final String bitrate;
  final String sampleRate;
  final int playCount;
  final int likes;
  final DateTime releaseDate;
  final List<LyricLine>? lyrics;
  final String? artistName;
  final String? albumTitle;
  final double? trendScore;
  final String? albumArt;
  final String? artist;
  final Color? accentColor;
  
  Song({
    required this.id,
    required this.title,
    required this.artistId,
    required this.albumId,
    required this.audioUrl,
    required this.coverUrl,
    required this.durationMs,
    required this.bitrate,
    required this.sampleRate,
    required this.playCount,
    required this.likes,
    required this.releaseDate,
    this.lyrics,
    this.artistName,
    this.albumTitle,
    this.trendScore,
    this.albumArt,
    this.artist,
    this.accentColor,
  });
  
  factory Song.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Song(
      id: doc.id,
      title: data['title'] ?? '',
      artistId: data['artistId'] ?? '',
      albumId: data['albumId'] ?? '',
      audioUrl: data['audioUrl'] ?? '',
      coverUrl: data['coverUrl'] ?? '',
      durationMs: data['durationMs'] ?? 0,
      bitrate: data['bitrate'] ?? '320kbps',
      sampleRate: data['sampleRate'] ?? '44.1kHz',
      playCount: data['playCount'] ?? 0,
      likes: data['likes'] ?? 0,
      releaseDate: data['releaseDate'] != null 
        ? (data['releaseDate'] as Timestamp).toDate()
        : DateTime.now(),
      lyrics: data['lyrics'] != null
        ? (data['lyrics'] as List)
            .map((l) => LyricLine.fromMap(l))
            .toList()
        : null,
      artistName: data['artistName'],
      albumTitle: data['albumTitle'],
      trendScore: data['trendScore']?.toDouble(),
      albumArt: data['albumArt'],
      artist: data['artist'],
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artistId': artistId,
      'albumId': albumId,
      'audioUrl': audioUrl,
      'coverUrl': coverUrl,
      'durationMs': durationMs,
      'bitrate': bitrate,
      'sampleRate': sampleRate,
      'playCount': playCount,
      'likes': likes,
      'releaseDate': releaseDate,
      'lyrics': lyrics?.map((l) => l.toMap()).toList(),
      'artistName': artistName,
      'albumTitle': albumTitle,
      'trendScore': trendScore,
      'albumArt': albumArt,
      'artist': artist,
    };
  }
  
  String get formattedDuration {
    final duration = Duration(milliseconds: durationMs);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
  
  String get formattedPlayCount {
    if (playCount < 1000) return playCount.toString();
    if (playCount < 1000000) return '${(playCount / 1000).toStringAsFixed(1)}K';
    return '${(playCount / 1000000).toStringAsFixed(1)}M';
  }
}

class LyricLine {
  final int timeMs;
  final String text;
  
  LyricLine({
    required this.timeMs,
    required this.text,
  });
  
  factory LyricLine.fromMap(Map<String, dynamic> map) {
    return LyricLine(
      timeMs: map['timeMs'] ?? 0,
      text: map['text'] ?? '',
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'timeMs': timeMs,
      'text': text,
    };
  }
}
