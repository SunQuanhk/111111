// lib/pages/music_page/widgets/lyrics_overlay.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'music_page.dart';
import 'song_model.dart';
import 'audio_provider.dart';

// Lyrics overlay widget
class LyricsOverlay extends ConsumerStatefulWidget {
  final Song song;

  const LyricsOverlay({
    super.key,
    required this.song,
  });

  @override
  ConsumerState<LyricsOverlay> createState() => _LyricsOverlayState();
}

class _LyricsOverlayState extends ConsumerState<LyricsOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final ScrollController _scrollController = ScrollController();
  int _currentLineIndex = 0;

  // Mock lyrics with timestamps
  final List<LyricLine> _lyrics = [
    LyricLine(0, "♪ Instrumental ♪"),
    LyricLine(10, "When the days are cold"),
    LyricLine(13, "And the cards all fold"),
    LyricLine(16, "And the saints we see"),
    LyricLine(19, "Are all made of gold"),
    LyricLine(22, "When your dreams all fail"),
    LyricLine(25, "And the ones we hail"),
    LyricLine(28, "Are the worst of all"),
    LyricLine(31, "And the blood's run stale"),
    LyricLine(34, "I wanna hide the truth"),
    LyricLine(37, "I wanna shelter you"),
    LyricLine(40, "But with the beast inside"),
    LyricLine(43, "There's nowhere we can hide"),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);

    // Update current line
    _updateCurrentLine(audio.position);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          height: 200,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(
                  0.8 * _animationController.value,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Lyrics',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.fullscreen,
                                color: Colors.white),
                            onPressed: _openFullLyrics,
                            iconSize: 20,
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.close, color: Colors.white),
                            onPressed: _closeLyrics,
                            iconSize: 20,
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Lyrics list
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      itemExtent: 40, // each line ~40px high
                      itemCount: _lyrics.length,
                      itemBuilder: (context, index) {
                        final line = _lyrics[index];
                        final isCurrentLine = index == _currentLineIndex;
                        final isPastLine = index < _currentLineIndex;

                        return AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: TextStyle(
                            color: isCurrentLine
                                ? Colors.purple
                                : isPastLine
                                    ? Colors.white54
                                    : Colors.white30,
                            fontSize: isCurrentLine ? 18 : 14,
                            fontWeight: isCurrentLine
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          child: Center(child: Text(line.text)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _updateCurrentLine(Duration position) {
    final seconds = position.inSeconds;
    for (int i = _lyrics.length - 1; i >= 0; i--) {
      if (seconds >= _lyrics[i].startTime) {
        if (i != _currentLineIndex) {
          setState(() => _currentLineIndex = i);
          _scrollToCurrentLine();
        }
        break;
      }
    }
  }

  void _scrollToCurrentLine() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _currentLineIndex * 40.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openFullLyrics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullLyricsPage(
          song: widget.song,
          lyrics: _lyrics,
        ),
      ),
    );
  }

  void _closeLyrics() {
    ref.read(lyricsEnabledProvider.notifier).state = false;
  }
}

// Simple LyricLine class
class LyricLine {
  final int startTime;
  final String text;
  LyricLine(this.startTime, this.text);
}

// Full lyrics page
class FullLyricsPage extends ConsumerWidget {
  final Song song;
  final List<LyricLine> lyrics;

  const FullLyricsPage({
    super.key,
    required this.song,
    required this.lyrics,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              song.title.isNotEmpty ? song.title : 'Unknown Title',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              song.artist ?? song.artistName ?? 'Unknown Artist',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.withOpacity(0.3),
              Colors.black,
            ],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: lyrics.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                lyrics[index].text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
            );
          },
        ),
      ),
    );
  }
}
