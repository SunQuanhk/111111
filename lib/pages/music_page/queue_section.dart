// lib/pages/music_page/sections/queue_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_provider.dart';

class QueueSection extends ConsumerStatefulWidget {
  const QueueSection({super.key});
  
  @override
  ConsumerState<QueueSection> createState() => _QueueSectionState();
}

class _QueueSectionState extends ConsumerState<QueueSection> {
  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final queue = audio.queue;
    final currentIndex = audio.currentIndex;
    
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade600, Colors.purple.shade400],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Queue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${queue.length} songs • ${_calculateTotalDuration(queue)}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          audio.clearQueue();
                        },
                        icon: const Icon(Icons.clear_all, color: Colors.white),
                        label: const Text('Clear', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Shuffle queue
                        },
                        icon: const Icon(Icons.shuffle, color: Colors.white),
                        label: const Text('Shuffle', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Now Playing
          if (audio.currentSong != null)
            Container(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.bar_chart, color: Colors.purple),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'NOW PLAYING',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          audio.currentSong!.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          audio.currentSong!.artistName ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          
          // Queue list
          Expanded(
            child: queue.isEmpty
              ? _buildEmptyQueue()
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: queue.length,
                  onReorder: (oldIndex, newIndex) {
                    // Reorder queue logic
                  },
                  itemBuilder: (context, index) {
                    final song = queue[index];
                    final isCurrentSong = index == currentIndex;
                    
                    return Card(
                      key: Key(song.id),
                      color: isCurrentSong 
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                        : null,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.drag_handle,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(song.coverUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                        title: Text(
                          song.title,
                          style: TextStyle(
                            fontWeight: isCurrentSong ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(song.artistName ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isCurrentSong)
                              const Icon(Icons.bar_chart, color: Colors.purple),
                            IconButton(
                              icon: const Icon(Icons.close),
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
  
  Widget _buildEmptyQueue() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.queue_music,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Queue is Empty',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add songs to your queue',
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  String _calculateTotalDuration(List<dynamic> songs) {
    final totalMs = songs.fold<int>(
      0, 
      (sum, song) => (song.durationMs ?? 0) + sum,
    );
    final duration = Duration(milliseconds: totalMs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes} min';
    }
  }
}
