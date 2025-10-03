// lib/pages/music_page/providers/audio_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_xhs/pages/music_page/song_model.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'song_model.dart';

class AudioController extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Song? _currentSong;
  List<Song> _queue = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  List<Song> get queue => _queue;
  int get currentIndex => _currentIndex;
  
  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  
  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    
    _audioPlayer.positionStream.listen((position) {
      _position = position;
      notifyListeners();
    });
    
    _audioPlayer.durationStream.listen((duration) {
      if (duration != null) {
        _duration = duration;
        notifyListeners();
      }
    });
    
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      
      // Auto-play next song when current ends
      if (state.processingState == ProcessingState.completed) {
        next();
      }
      
      notifyListeners();
    });
  }
  
  Future<void> playSong(Song song) async {
    try {
      _currentSong = song;
      await _audioPlayer.setUrl(song.audioUrl);
      await _audioPlayer.play();
      notifyListeners();
    } catch (e) {
      debugPrint('Error playing song: $e');
    }
  }
  
  Future<void> play() async {
    try {
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error playing: $e');
    }
  }
  
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      debugPrint('Error pausing: $e');
    }
  }
  
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
    } catch (e) {
      debugPrint('Error seeking: $e');
    }
  }
  
  Future<void> next() async {
    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      await playSong(_queue[_currentIndex]);
    }
  }
  
  Future<void> previous() async {
    if (_position.inSeconds > 3) {
      // If more than 3 seconds played, restart current song
      await seek(Duration.zero);
    } else if (_currentIndex > 0) {
      // Otherwise, go to previous song
      _currentIndex--;
      await playSong(_queue[_currentIndex]);
    }
  }
  
  void setQueue(List<Song> songs, {int startIndex = 0}) {
    _queue = songs;
    _currentIndex = startIndex;
    if (_queue.isNotEmpty) {
      playSong(_queue[_currentIndex]);
    }
  }
  
  void addToQueue(Song song) {
    _queue.add(song);
    notifyListeners();
  }
  
  void removeFromQueue(int index) {
    if (index < _queue.length) {
      _queue.removeAt(index);
      if (_currentIndex >= _queue.length && _queue.isNotEmpty) {
        _currentIndex = _queue.length - 1;
      }
      notifyListeners();
    }
  }
  
  void clearQueue() {
    _queue.clear();
    _currentIndex = 0;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

// Riverpod Provider
final audioControllerProvider = ChangeNotifierProvider<AudioController>((ref) {
  final controller = AudioController();
  controller.init();
  return controller;
});