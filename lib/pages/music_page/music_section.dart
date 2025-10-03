// lib/pages/music_page/models/music_section.dart
import 'package:flutter/material.dart';

enum MusicSection {
  forYou(
    'for_you',
    'For You',
    Icons.star,
    'Personalized recommendations',
    null,
  ),
  charts(
    'charts',
    'Charts',
    Icons.trending_up,
    'Top songs worldwide',
    null,
  ),
  newReleases(
    'new_releases',
    'New Releases',
    Icons.new_releases,
    'Fresh music daily',
    'NEW',
  ),
  genres(
    'genres',
    'Genres & Moods',
    Icons.category,
    'Browse by style',
    null,
  ),
  playlists(
    'playlists',
    'Playlists',
    Icons.playlist_play,
    'Your collections',
    null,
  ),
  radio(
    'radio',
    'Radio',
    Icons.radio,
    'Live & curated stations',
    'LIVE',
  ),
  aiMixes(
    'ai_mixes',
    'AI Mixes',
    Icons.auto_awesome,
    'Smart playlists for you',
    'AI',
  ),
  downloads(
    'downloads',
    'Downloads',
    Icons.download,
    'Offline music',
    null,
  ),
  queue(
    'queue',
    'Queue',
    Icons.queue_music,
    'Up next',
    null,
  ),
  history(
    'history',
    'History',
    Icons.history,
    'Recently played',
    null,
  ),
  equalizer(
    'equalizer',
    'Equalizer',
    Icons.equalizer,
    'Sound settings',
    null,
  ),
  settings(
    'settings',
    'Settings',
    Icons.settings,
    'App preferences',
    null,
  );
  
  final String id;
  final String title;
  final IconData icon;
  final String? description;
  final String? badge;
  
  const MusicSection(
    this.id,
    this.title,
    this.icon,
    this.description,
    this.badge,
  );
}
