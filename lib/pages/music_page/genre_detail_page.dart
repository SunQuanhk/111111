import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// adjust these two imports to your actual paths
import 'song_model.dart';               // <-- lib/pages/music_page/models/song_model.dart
import 'audio_provider.dart';      // <-- change if your provider lives elsewhere

import 'genre_models.dart';            // shared Genre/Mood models
import '../../firebase_service.dart';

class GenreDetailPage extends ConsumerStatefulWidget {
  final Genre genre;

  const GenreDetailPage({
    super.key,
    required this.genre,
  });

  @override
  ConsumerState<GenreDetailPage> createState() => _GenreDetailPageState();
}

class _GenreDetailPageState extends ConsumerState<GenreDetailPage> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.genre.name),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.genre.color.withOpacity(0.8),
                      widget.genre.color.withOpacity(0.6),
                    ],
                  ),
                ),
                child: Icon(
                  widget.genre.icon,
                  size: 80,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
            ),
          ),

          // Sub-genres
          if (widget.genre.subGenres.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: widget.genre.subGenres.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(widget.genre.subGenres[index]),
                        selected: false,
                        onSelected: (selected) {
                          // TODO: filter by sub-genre if you want
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

          // Songs list
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: StreamBuilder<List<Song>>(
              stream: _firebaseService.getSongsByGenre(widget.genre.name),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: Text('Error: ${snapshot.error}'),
                      ),
                    ),
                  );
                }

                final songs = snapshot.data ?? const <Song>[];

                if (songs.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 100),
                        child: Column(
                          children: [
                            Icon(Icons.music_off, size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No ${widget.genre.name} songs available',
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final song = songs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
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
                          trailing: IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => audio.setQueue(songs, startIndex: index),
                          ),
                        ),
                      );
                    },
                    childCount: songs.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ⛔️ Do NOT re-declare `Genre` here. It comes from ../models/genre_models.dart
