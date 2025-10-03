import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// adjust these paths to your structure
import 'genre_models.dart';          // <-- contains Mood (and Genre)
import 'song_model.dart';            // <-- your Song model
import 'audio_provider.dart';   // <-- audioControllerProvider
import 'mock_data_service.dart';// <-- returns List<Song>

class MoodPlaylistPage extends ConsumerStatefulWidget {
  final Mood mood;

  const MoodPlaylistPage({super.key, required this.mood});

  @override
  ConsumerState<MoodPlaylistPage> createState() => _MoodPlaylistPageState();
}

class _MoodPlaylistPageState extends ConsumerState<MoodPlaylistPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final MockDataService _mockData = MockDataService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final List<Song> songs = _mockData.getRandomSongs(20); // TODO: filter by widget.mood

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Animated header
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.mood.name),
              background: AnimatedBuilder(
                animation: _animationController,
                builder: (context, _) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.mood.color.withOpacity(0.8),
                          widget.mood.color.withOpacity(0.5 + (_animationController.value * 0.3)),
                          widget.mood.color.withOpacity(0.3),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform.scale(
                            scale: 1 + (_animationController.value * 0.1),
                            child: Text(widget.mood.emoji, style: const TextStyle(fontSize: 80)),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getMoodDescription(),
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Playlist controls
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: songs.isEmpty ? null : () => audio.setQueue(songs),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play All'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.mood.color,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: songs.isEmpty
                          ? null
                          : () {
                              final shuffled = List<Song>.from(songs)..shuffle();
                              audio.setQueue(shuffled);
                            },
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Shuffle'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Songs list
          if (songs.isEmpty)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No songs available for this mood'),
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.coverUrl.isNotEmpty ? song.coverUrl : 'https://picsum.photos/50',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey[300],
                          child: const Icon(Icons.music_note),
                        ),
                      ),
                    ),
                    title: Text(song.title),
                    subtitle: Text(song.artistName ?? song.artist ?? 'Unknown Artist'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          song.formattedDuration,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () => _showSongOptions(song),
                        ),
                      ],
                    ),
                    onTap: () => audio.setQueue(songs, startIndex: index),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _getMoodDescription() {
    switch (widget.mood.name) {
      case 'Happy':
        return 'Upbeat songs to boost your mood';
      case 'Sad':
        return 'Emotional tracks for reflective moments';
      case 'Energetic':
        return 'High-energy music to get you moving';
      case 'Relaxed':
        return 'Calm tunes for peaceful moments';
      case 'Romantic':
        return 'Love songs and romantic ballads';
      case 'Focus':
        return 'Music to help you concentrate';
      case 'Party':
        return 'Dance hits for celebration';
      case 'Sleep':
        return 'Gentle sounds for better sleep';
      case 'Workout':
        return 'Motivating beats for exercise';
      case 'Study':
        return 'Background music for studying';
      case 'Meditation':
        return 'Peaceful sounds for mindfulness';
      case 'Road Trip':
        return 'Perfect tracks for the journey';
      default:
        return 'Music for your ${widget.mood.name} mood';
    }
  }

  void _showSongOptions(Song song) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.playlist_add), title: const Text('Add to Playlist'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.queue_music), title: const Text('Add to Queue'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.share), title: const Text('Share'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.album), title: const Text('Go to Album'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.person), title: const Text('Go to Artist'), onTap: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }
}
