// lib/pages/music_page/sections/mock_data_service.dart
import 'dart:math';
import 'song_model.dart';

class MockDataService {
  final Random _random = Random();

  // Mock song database
  final List<Map<String, dynamic>> _mockSongs = [
    {
      'title': 'Blinding Lights',
      'artist': 'The Weeknd',
      'album': 'After Hours',
      'duration': 200,
      'coverUrl': 'https://picsum.photos/seed/song1/300',
      'genre': 'Pop',
    },
    {
      'title': 'Levitating',
      'artist': 'Dua Lipa',
      'album': 'Future Nostalgia',
      'duration': 203,
      'coverUrl': 'https://picsum.photos/seed/song2/300',
      'genre': 'Pop',
    },
    {
      'title': 'Shape of You',
      'artist': 'Ed Sheeran',
      'album': '÷ (Divide)',
      'duration': 233,
      'coverUrl': 'https://picsum.photos/seed/song3/300',
      'genre': 'Pop',
    },
    {
      'title': 'Bohemian Rhapsody',
      'artist': 'Queen',
      'album': 'A Night at the Opera',
      'duration': 354,
      'coverUrl': 'https://picsum.photos/seed/song4/300',
      'genre': 'Rock',
    },
    {
      'title': 'Hotel California',
      'artist': 'Eagles',
      'album': 'Hotel California',
      'duration': 391,
      'coverUrl': 'https://picsum.photos/seed/song5/300',
      'genre': 'Rock',
    },
    {
      'title': 'Smells Like Teen Spirit',
      'artist': 'Nirvana',
      'album': 'Nevermind',
      'duration': 301,
      'coverUrl': 'https://picsum.photos/seed/song6/300',
      'genre': 'Rock',
    },
    {
      'title': 'Bad Guy',
      'artist': 'Billie Eilish',
      'album': 'When We All Fall Asleep',
      'duration': 194,
      'coverUrl': 'https://picsum.photos/seed/song7/300',
      'genre': 'Alternative',
    },
    {
      'title': 'Circles',
      'artist': 'Post Malone',
      'album': 'Hollywood\'s Bleeding',
      'duration': 215,
      'coverUrl': 'https://picsum.photos/seed/song8/300',
      'genre': 'Hip-Hop',
    },
    {
      'title': 'Watermelon Sugar',
      'artist': 'Harry Styles',
      'album': 'Fine Line',
      'duration': 174,
      'coverUrl': 'https://picsum.photos/seed/song9/300',
      'genre': 'Pop',
    },
    {
      'title': 'drivers license',
      'artist': 'Olivia Rodrigo',
      'album': 'SOUR',
      'duration': 242,
      'coverUrl': 'https://picsum.photos/seed/song10/300',
      'genre': 'Pop',
    },
    {
      'title': 'Peaches',
      'artist': 'Justin Bieber',
      'album': 'Justice',
      'duration': 198,
      'coverUrl': 'https://picsum.photos/seed/song11/300',
      'genre': 'R&B',
    },
    {
      'title': 'Stay',
      'artist': 'The Kid LAROI & Justin Bieber',
      'album': 'F*ck Love 3',
      'duration': 141,
      'coverUrl': 'https://picsum.photos/seed/song12/300',
      'genre': 'Pop',
    },
    {
      'title': 'Good 4 U',
      'artist': 'Olivia Rodrigo',
      'album': 'SOUR',
      'duration': 178,
      'coverUrl': 'https://picsum.photos/seed/song13/300',
      'genre': 'Pop Rock',
    },
    {
      'title': 'Save Your Tears',
      'artist': 'The Weeknd',
      'album': 'After Hours',
      'duration': 215,
      'coverUrl': 'https://picsum.photos/seed/song14/300',
      'genre': 'Pop',
    },
    {
      'title': 'Heat Waves',
      'artist': 'Glass Animals',
      'album': 'Dreamland',
      'duration': 238,
      'coverUrl': 'https://picsum.photos/seed/song15/300',
      'genre': 'Indie',
    },
    {
      'title': 'Someone You Loved',
      'artist': 'Lewis Capaldi',
      'album': 'Divinely Uninspired',
      'duration': 182,
      'coverUrl': 'https://picsum.photos/seed/song16/300',
      'genre': 'Pop',
    },
    {
      'title': 'Sunflower',
      'artist': 'Post Malone & Swae Lee',
      'album': 'Spider-Man: Into the Spider-Verse',
      'duration': 158,
      'coverUrl': 'https://picsum.photos/seed/song17/300',
      'genre': 'Hip-Hop',
    },
    {
      'title': 'Dance Monkey',
      'artist': 'Tones and I',
      'album': 'The Kids Are Coming',
      'duration': 209,
      'coverUrl': 'https://picsum.photos/seed/song18/300',
      'genre': 'Pop',
    },
    {
      'title': 'Believer',
      'artist': 'Imagine Dragons',
      'album': 'Evolve',
      'duration': 204,
      'coverUrl': 'https://picsum.photos/seed/song19/300',
      'genre': 'Alternative',
    },
    {
      'title': 'Thunder',
      'artist': 'Imagine Dragons',
      'album': 'Evolve',
      'duration': 187,
      'coverUrl': 'https://picsum.photos/seed/song20/300',
      'genre': 'Alternative',
    },
    {
      'title': 'Radioactive',
      'artist': 'Imagine Dragons',
      'album': 'Night Visions',
      'duration': 186,
      'coverUrl': 'https://picsum.photos/seed/song21/300',
      'genre': 'Alternative',
    },
    {
      'title': 'Perfect',
      'artist': 'Ed Sheeran',
      'album': '÷ (Divide)',
      'duration': 263,
      'coverUrl': 'https://picsum.photos/seed/song22/300',
      'genre': 'Pop',
    },
    {
      'title': 'Shallow',
      'artist': 'Lady Gaga & Bradley Cooper',
      'album': 'A Star Is Born',
      'duration': 215,
      'coverUrl': 'https://picsum.photos/seed/song23/300',
      'genre': 'Pop',
    },
    {
      'title': 'Señorita',
      'artist': 'Shawn Mendes & Camila Cabello',
      'album': 'Señorita',
      'duration': 190,
      'coverUrl': 'https://picsum.photos/seed/song24/300',
      'genre': 'Pop',
    },
    {
      'title': 'Without Me',
      'artist': 'Halsey',
      'album': 'Manic',
      'duration': 201,
      'coverUrl': 'https://picsum.photos/seed/song25/300',
      'genre': 'Pop',
    },
    {
      'title': 'Memories',
      'artist': 'Maroon 5',
      'album': 'Jordi',
      'duration': 189,
      'coverUrl': 'https://picsum.photos/seed/song26/300',
      'genre': 'Pop',
    },
    {
      'title': 'Old Town Road',
      'artist': 'Lil Nas X',
      'album': '7',
      'duration': 113,
      'coverUrl': 'https://picsum.photos/seed/song27/300',
      'genre': 'Country Rap',
    },
    {
      'title': 'Roses',
      'artist': 'SAINt JHN',
      'album': 'Ghetto Lenny\'s Love Songs',
      'duration': 175,
      'coverUrl': 'https://picsum.photos/seed/song28/300',
      'genre': 'Hip-Hop',
    },
    {
      'title': 'Mood',
      'artist': '24kGoldn feat. iann dior',
      'album': 'El Dorado',
      'duration': 140,
      'coverUrl': 'https://picsum.photos/seed/song29/300',
      'genre': 'Hip-Hop',
    },
    {
      'title': 'Positions',
      'artist': 'Ariana Grande',
      'album': 'Positions',
      'duration': 172,
      'coverUrl': 'https://picsum.photos/seed/song30/300',
      'genre': 'R&B',
    },
  ];

  /// Get a random selection of songs
  List<Song> getRandomSongs(int count) {
    final shuffled = List<Map<String, dynamic>>.from(_mockSongs)..shuffle(_random);
    final selected = shuffled.take(count.clamp(0, _mockSongs.length));
    
    return selected.map((data) => _createSong(data)).toList();
  }

  /// Get all mock songs
  List<Song> getAllSongs() {
    return _mockSongs.map((data) => _createSong(data)).toList();
  }

  /// Get songs by genre
  List<Song> getSongsByGenre(String genre) {
    final filtered = _mockSongs.where((s) => s['genre'] == genre);
    return filtered.map((data) => _createSong(data)).toList();
  }

  /// Get a single random song
  Song getRandomSong() {
    final data = _mockSongs[_random.nextInt(_mockSongs.length)];
    return _createSong(data);
  }

  /// Helper to create Song object from map
  Song _createSong(Map<String, dynamic> data) {
    final durationSeconds = data['duration'] as int;
    return Song(
      id: '${data['title']}-${data['artist']}'.hashCode.abs().toString(),
      title: data['title'] as String,
      artistId: 'artist_${data['artist'].hashCode.abs()}',
      albumId: 'album_${data['album'].hashCode.abs()}',
      audioUrl: 'https://example.com/audio/${data['title']}.mp3',
      coverUrl: data['coverUrl'] as String,
      durationMs: durationSeconds * 1000,
      bitrate: '320kbps',
      sampleRate: '44.1kHz',
      playCount: _random.nextInt(1000000) + 10000,
      likes: _random.nextInt(50000) + 1000,
      releaseDate: DateTime.now().subtract(
        Duration(days: _random.nextInt(1825)),
      ),
      artistName: data['artist'] as String,
      albumTitle: data['album'] as String,
      artist: data['artist'] as String,
      albumArt: data['coverUrl'] as String,
      trendScore: _random.nextDouble() * 100,
    );
  }
}