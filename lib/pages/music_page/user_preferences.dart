// lib/pages/music_page/models/user_preferences.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  final String username;
  final String avatarUrl;
  final bool animatedBackground;
  final bool autoPlay;
  final String audioQuality;
  final bool crossfadeEnabled;
  final int crossfadeDuration;
  final bool gaplessPlayback;
  final bool showLyrics;
  final bool dataSaver;
  final bool downloadOnlyOnWifi;
  final String theme;
  
  UserPreferences({
    this.username = 'User',
    this.avatarUrl = 'https://i.pravatar.cc/150',
    this.animatedBackground = true,
    this.autoPlay = true,
    this.audioQuality = 'high',
    this.crossfadeEnabled = true,
    this.crossfadeDuration = 5,
    this.gaplessPlayback = true,
    this.showLyrics = true,
    this.dataSaver = false,
    this.downloadOnlyOnWifi = true,
    this.theme = 'system',
  });
  
  UserPreferences copyWith({
    String? username,
    String? avatarUrl,
    bool? animatedBackground,
    bool? autoPlay,
    String? audioQuality,
    bool? crossfadeEnabled,
    int? crossfadeDuration,
    bool? gaplessPlayback,
    bool? showLyrics,
    bool? dataSaver,
    bool? downloadOnlyOnWifi,
    String? theme,
  }) {
    return UserPreferences(
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      animatedBackground: animatedBackground ?? this.animatedBackground,
      autoPlay: autoPlay ?? this.autoPlay,
      audioQuality: audioQuality ?? this.audioQuality,
      crossfadeEnabled: crossfadeEnabled ?? this.crossfadeEnabled,
      crossfadeDuration: crossfadeDuration ?? this.crossfadeDuration,
      gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
      showLyrics: showLyrics ?? this.showLyrics,
      dataSaver: dataSaver ?? this.dataSaver,
      downloadOnlyOnWifi: downloadOnlyOnWifi ?? this.downloadOnlyOnWifi,
      theme: theme ?? this.theme,
    );
  }
}

class UserPreferencesNotifier extends StateNotifier<UserPreferences> {
  UserPreferencesNotifier() : super(UserPreferences());
  
  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    state = UserPreferences(
      username: prefs.getString('username') ?? 'User',
      avatarUrl: prefs.getString('avatarUrl') ?? 'https://i.pravatar.cc/150',
      animatedBackground: prefs.getBool('animatedBackground') ?? true,
      autoPlay: prefs.getBool('autoPlay') ?? true,
      audioQuality: prefs.getString('audioQuality') ?? 'high',
      crossfadeEnabled: prefs.getBool('crossfadeEnabled') ?? true,
      crossfadeDuration: prefs.getInt('crossfadeDuration') ?? 5,
      gaplessPlayback: prefs.getBool('gaplessPlayback') ?? true,
      showLyrics: prefs.getBool('showLyrics') ?? true,
      dataSaver: prefs.getBool('dataSaver') ?? false,
      downloadOnlyOnWifi: prefs.getBool('downloadOnlyOnWifi') ?? true,
      theme: prefs.getString('theme') ?? 'system',
    );
  }
  
  Future<void> updateUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
    state = state.copyWith(username: username);
  }
  
  Future<void> updateAvatarUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('avatarUrl', url);
    state = state.copyWith(avatarUrl: url);
  }
  
  Future<void> toggleAnimatedBackground() async {
    final prefs = await SharedPreferences.getInstance();
    final newValue = !state.animatedBackground;
    await prefs.setBool('animatedBackground', newValue);
    state = state.copyWith(animatedBackground: newValue);
  }
  
  Future<void> updateAudioQuality(String quality) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('audioQuality', quality);
    state = state.copyWith(audioQuality: quality);
  }
  
  Future<void> toggleCrossfade() async {
    final prefs = await SharedPreferences.getInstance();
    final newValue = !state.crossfadeEnabled;
    await prefs.setBool('crossfadeEnabled', newValue);
    state = state.copyWith(crossfadeEnabled: newValue);
  }
  
  Future<void> updateCrossfadeDuration(int duration) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('crossfadeDuration', duration);
    state = state.copyWith(crossfadeDuration: duration);
  }
  
  Future<void> updateTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    state = state.copyWith(theme: theme);
  }
}