// lib/pages/music_page/sections/downloads_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'song_model.dart';
import 'audio_provider.dart';

class DownloadsSection extends ConsumerStatefulWidget {
  const DownloadsSection({super.key});
  
  @override
  ConsumerState<DownloadsSection> createState() => _DownloadsSectionState();
}

class _DownloadsSectionState extends ConsumerState<DownloadsSection> {
  final List<DownloadedSong> _downloadedSongs = []; // Would load from local storage
  bool _showOnlyOffline = false;
  
  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    
    return Scaffold(
      body: Column(
        children: [
          // Header with stats
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade600, Colors.green.shade400],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Downloads',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_downloadedSongs.length} songs • ${_calculateTotalSize()}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.download_done,
                      color: Colors.white,
                      size: 48,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Storage Used',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _calculateTotalSize(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Available',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '12.5 GB',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Filter options
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Offline Mode'),
                  selected: _showOnlyOffline,
                  onSelected: (selected) {
                    setState(() {
                      _showOnlyOffline = selected;
                    });
                  },
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Download Queue'),
                  onPressed: _showDownloadQueue,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: _showDownloadSettings,
                ),
              ],
            ),
          ),
          
          // Downloaded songs list
          Expanded(
            child: _downloadedSongs.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _downloadedSongs.length,
                  itemBuilder: (context, index) {
                    final download = _downloadedSongs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Stack(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(download.song.coverUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.download_done,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        title: Text(download.song.title),
                        subtitle: Text(
                          '${download.song.artistName} • ${download.fileSize}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: PopupMenuButton<String>(
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'play',
                              child: Text('Play'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Remove Download'),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'play') {
                              audio.playSong(download.song);
                            } else if (value == 'delete') {
                              _removeDownload(download);
                            }
                          },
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
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_download,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'No Downloads Yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Download songs to listen offline',
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.explore),
            label: const Text('Browse Music'),
          ),
        ],
      ),
    );
  }
  
  String _calculateTotalSize() {
    // Calculate total size of downloads
    return '${_downloadedSongs.length * 5} MB';
  }
  
  void _showDownloadQueue() {
    // Show download queue
  }
  
  void _showDownloadSettings() {
    // Show download settings
  }
  
  void _removeDownload(DownloadedSong download) {
    setState(() {
      _downloadedSongs.remove(download);
    });
  }
}

class DownloadedSong {
  final Song song;
  final String filePath;
  final String fileSize;
  final DateTime downloadedAt;
  
  DownloadedSong({
    required this.song,
    required this.filePath,
    required this.fileSize,
    required this.downloadedAt,
  });
}