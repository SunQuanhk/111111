// lib/pages/music_page/pages/full_player_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_xhs/pages/music_page/audio_provider.dart';
import 'package:get/get.dart';
import 'dart:ui';
import 'song_model.dart';
import 'audio_provider.dart';
import 'vinyl_record_widget.dart';

class FullPlayerPage extends ConsumerStatefulWidget {
  final Song song;

  const FullPlayerPage({super.key, required this.song});

  @override
  ConsumerState<FullPlayerPage> createState() => _FullPlayerPageState();
}

class _FullPlayerPageState extends ConsumerState<FullPlayerPage>
    with TickerProviderStateMixin {
  late AnimationController _coverController;
  late AnimationController _controlsController;
  bool _showLyrics = false;
  bool _showQueue = false;
  double _volume = 1.0;
  bool _isLiked = false;
  ScrollController _lyricsController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    _coverController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    
    _controlsController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _coverController.forward();
    _controlsController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.song.accentColor?.withOpacity(0.8) ?? Colors.purple.shade800,
              widget.song.accentColor?.withOpacity(0.6) ?? Colors.purple.shade600,
              Colors.black87,
              Colors.black,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              _buildAppBar(),
              
              // Main Content Area
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  child: _showQueue 
                    ? _buildQueueView() 
                    : _showLyrics 
                      ? _buildLyricsView() 
                      : _buildMainView(audio),
                ),
              ),
              
              // Song Info
              _buildSongInfo(),
              
              // Progress Bar
              _buildProgressBar(audio),
              
              // Main Controls
              _buildMainControls(audio),
              
              // Action Buttons
              _buildActionButtons(audio),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 32),
            color: Colors.white,
            onPressed: () => Get.back(),
          ),
          Column(
            children: [
              const Text(
                'PLAYING NOW',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'From ${widget.song.albumTitle ?? "Unknown Album"}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: _handleMenuOption,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'share', child: Text('Share')),
              const PopupMenuItem(value: 'playlist', child: Text('Add to playlist')),
              const PopupMenuItem(value: 'album', child: Text('Go to album')),
              const PopupMenuItem(value: 'artist', child: Text('Go to artist')),
              const PopupMenuItem(value: 'radio', child: Text('Start radio')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainView(AudioController audio) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Album Art with Animation
        ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(
              parent: _coverController,
              curve: Curves.easeOutBack,
            ),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            height: MediaQuery.of(context).size.width * 0.8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Album Cover
                  Image.network(
                    widget.song.coverUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[800],
                        child: const Icon(
                          Icons.music_note,
                          size: 100,
                          color: Colors.white30,
                        ),
                      );
                    },
                  ),
                  // Glass effect overlay
                  if (audio.isPlaying)
                    Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 1.5,
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.1),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLyricsView() {
    // Mock lyrics for demonstration
    final List<String> mockLyrics = [
      "♪ Instrumental ♪",
      "Verse 1:",
      "Walking down this endless road",
      "With dreams that I have sowed",
      "The sun sets in the distance far",
      "Guiding me like a shining star",
      "",
      "Chorus:",
      "We'll make it through the night",
      "Together we'll be alright",
      "The music plays our song",
      "We'll dance until the dawn",
      "",
      "Verse 2:",
      "Every beat tells our story",
      "Moments filled with glory",
      "The rhythm of our hearts align",
      "In this moment, you are mine",
    ];
    
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListView.builder(
        controller: _lyricsController,
        itemCount: mockLyrics.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              mockLyrics[index],
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 18,
                height: 1.5,
                fontWeight: mockLyrics[index].startsWith("Chorus") || 
                          mockLyrics[index].startsWith("Verse") 
                          ? FontWeight.bold 
                          : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          );
        },
      ),
    );
  }

  Widget _buildQueueView() {
    final audio = ref.watch(audioControllerProvider);
    
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Up Next',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: audio.queue.length,
              onReorder: (oldIndex, newIndex) {
                // Handle reordering
              },
              itemBuilder: (context, index) {
                final song = audio.queue[index];
                final isCurrentSong = index == audio.currentIndex;
                
                return Card(
                  key: Key(song.id),
                  color: isCurrentSong 
                    ? Colors.purple.withOpacity(0.3) 
                    : Colors.white.withOpacity(0.1),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.coverUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isCurrentSong ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      song.artistName ?? 'Unknown',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCurrentSong)
                          const Icon(Icons.bar_chart, color: Colors.purple),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54),
                          onPressed: () => audio.removeFromQueue(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          const SizedBox(height: 30),
          Text(
            widget.song.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              // Navigate to artist page
            },
            child: Text(
              widget.song.artistName ?? 'Unknown Artist',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(AudioController audio) {
    return StreamBuilder<Duration>(
      stream: audio.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = audio.duration;
        
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white.withOpacity(0.3),
                  thumbColor: Colors.white,
                  overlayColor: Colors.white.withOpacity(0.2),
                ),
                child: Slider(
                  value: position.inSeconds.toDouble(),
                  max: duration.inSeconds.toDouble(),
                  onChanged: (value) {
                    audio.seek(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(position),
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  Text(
                    _formatDuration(duration),
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainControls(AudioController audio) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Shuffle
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () {},
            color: Colors.white70,
            iconSize: 28,
          ),
          
          const SizedBox(width: 30),
          
          // Previous
          IconButton(
            icon: const Icon(Icons.skip_previous),
            onPressed: audio.previous,
            iconSize: 42,
            color: Colors.white,
          ),
          
          const SizedBox(width: 20),
          
          // Play/Pause
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                audio.isPlaying ? Icons.pause : Icons.play_arrow,
                size: 40,
              ),
              onPressed: audio.isPlaying ? audio.pause : audio.play,
              color: Colors.black,
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Next
          IconButton(
            icon: const Icon(Icons.skip_next),
            onPressed: audio.next,
            iconSize: 42,
            color: Colors.white,
          ),
          
          const SizedBox(width: 30),
          
          // Repeat
          IconButton(
            icon: const Icon(Icons.repeat),
            onPressed: () {},
            color: Colors.white70,
            iconSize: 28,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AudioController audio) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Download
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              _showSnackbar('Download feature coming soon');
            },
            color: Colors.white,
            iconSize: 28,
          ),
          
          // Like
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: IconButton(
              key: ValueKey(_isLiked),
              icon: Icon(
                _isLiked ? Icons.favorite : Icons.favorite_border,
                color: _isLiked ? Colors.red : Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _isLiked = !_isLiked;
                });
                _showSnackbar(_isLiked ? 'Added to favorites' : 'Removed from favorites');
              },
              iconSize: 28,
            ),
          ),
          
          // Lyrics
          IconButton(
            icon: Icon(
              Icons.lyrics_outlined,
              color: _showLyrics ? Colors.purple : Colors.white,
            ),
            onPressed: () => setState(() {
              _showLyrics = !_showLyrics;
              _showQueue = false;
            }),
            iconSize: 28,
          ),
          
          // Queue
          IconButton(
            icon: Icon(
              Icons.queue_music,
              color: _showQueue ? Colors.purple : Colors.white,
            ),
            onPressed: () => setState(() {
              _showQueue = !_showQueue;
              _showLyrics = false;
            }),
            iconSize: 28,
          ),
          
          // Share
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              _showSnackbar('Share feature coming soon');
            },
            color: Colors.white,
            iconSize: 28,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${duration.inMinutes}:${twoDigits(duration.inSeconds % 60)}';
  }
  
  void _handleMenuOption(String option) {
    switch (option) {
      case 'share':
        _showSnackbar('Share feature coming soon');
        break;
      case 'playlist':
        _showSnackbar('Add to playlist coming soon');
        break;
      case 'album':
        _showSnackbar('Album view coming soon');
        break;
      case 'artist':
        _showSnackbar('Artist page coming soon');
        break;
      case 'radio':
        _showSnackbar('Radio feature coming soon');
        break;
    }
  }
  
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _coverController.dispose();
    _controlsController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }
}