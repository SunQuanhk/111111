// lib/pages/music_page/playlist_detail_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';

class PlaylistDetailPage extends ConsumerStatefulWidget {
  final String playlistId;
  final Map<String, dynamic> playlist;
  
  const PlaylistDetailPage({
    super.key,
    required this.playlistId,
    required this.playlist,
  });
  
  @override
  ConsumerState<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends ConsumerState<PlaylistDetailPage> {
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final showTitle = _scrollController.offset > 200;
      if (showTitle != _showTitle) {
        setState(() {
          _showTitle = showTitle;
        });
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // App Bar with playlist header
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: Colors.purple,
                title: AnimatedOpacity(
                  opacity: _showTitle ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(widget.playlist['name'] ?? 'Playlist'),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background image with blur
                      Image.network(
                        widget.playlist['coverImage'] ?? 'https://picsum.photos/400',
                        fit: BoxFit.cover,
                      ),
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Colors.black.withOpacity(0.3),
                        ),
                      ),
                      
                      // Playlist info
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      image: NetworkImage(
                                        widget.playlist['coverImage'] ?? 
                                        'https://picsum.photos/200',
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.5),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.playlist['name'] ?? 'Untitled',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        widget.playlist['description'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person,
                                            size: 16,
                                            color: Colors.white70,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Created by You',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          const Icon(
                                            Icons.access_time,
                                            size: 16,
                                            color: Colors.white70,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '2h 34m',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            
                            // Action buttons
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _playPlaylist,
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Play'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: _shufflePlay,
                                  icon: const Icon(Icons.shuffle),
                                  label: const Text('Shuffle'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.white),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.download),
                                  color: Colors.white,
                                  onPressed: _downloadPlaylist,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share),
                                  color: Colors.white,
                                  onPressed: _sharePlaylist,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.more_vert),
                                  color: Colors.white,
                                  onPressed: _showMoreOptions,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Search bar
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Find in playlist',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                    onChanged: (value) {
                      // Filter songs
                    },
                  ),
                ),
              ),
              
              // Songs list
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                  .collection('playlists')
                  .doc(widget.playlistId)
                  .collection('songs')
                  .orderBy('addedAt', descending: false)
                  .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  
                  final songs = snapshot.data!.docs;
                  
                  if (songs.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_off,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No songs yet',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _addSongs,
                              icon: const Icon(Icons.add),
                              label: const Text('Add Songs'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  
                  return SliverReorderableList(
                    itemCount: songs.length,
                    onReorder: (oldIndex, newIndex) {
                      // Reorder songs
                    },
                    itemBuilder: (context, index) {
                      final song = songs[index].data() as Map<String, dynamic>;
                      
                      return ReorderableDragStartListener(
                        key: ValueKey(songs[index].id),
                        index: index,
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.drag_handle),
                                const SizedBox(width: 8),
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    image: DecorationImage(
                                      image: NetworkImage(song['albumArt'] ?? ''),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(song['title'] ?? ''),
                            subtitle: Text(song['artist'] ?? ''),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatDuration(song['duration'] ?? 0),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'remove',
                                      child: Text('Remove from playlist'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'album',
                                      child: Text('Go to album'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'artist',
                                      child: Text('Go to artist'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            onTap: () => _playSong(song, index),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          
          // Floating Add Button
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: _addSongs,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
  
  void _playPlaylist() {
    // Play entire playlist
  }
  
  void _shufflePlay() {
    // Shuffle and play
  }
  
  void _downloadPlaylist() {
    // Download all songs
  }
  
  void _sharePlaylist() {
    // Share playlist link
  }
  
  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Playlist'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('Invite Collaborators'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Duplicate Playlist'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Playlist', style: TextStyle(color: Colors.red)),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
  
  void _addSongs() {
    // Show add songs dialog
  }
  
  void _playSong(Map<String, dynamic> song, int index) {
    // Play song from playlist
  }
}