// lib/pages/music_page/sections/new_releases_section.dart
import 'package:flutter/material.dart';

class NewReleasesSection extends StatelessWidget {
  const NewReleasesSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'New Releases',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Featured New Release
        Container(
          height: 200,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.pink.shade400, Colors.purple.shade600],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: const DecorationImage(
                    image: NetworkImage('https://picsum.photos/160'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ALBUM OF THE WEEK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'New Album Title',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Artist Name',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // New Singles & EPs
        const Text(
          'New Singles & EPs',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.8,
          ),
          itemCount: 20,
          itemBuilder: (context, index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage('https://picsum.photos/200?random=$index'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Song ${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Artist ${index + 1}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// Additional section stubs that need to be implemented
// These are placeholder implementations - you can expand them as needed

class RadioSection extends StatelessWidget {
  const RadioSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Radio Section - Coming Soon'),
    );
  }
}

class DownloadsSection extends StatelessWidget {
  const DownloadsSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Downloads Section - Coming Soon'),
    );
  }
}

class QueueSection extends StatelessWidget {
  const QueueSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Queue Section - Coming Soon'),
    );
  }
}

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('History Section - Coming Soon'),
    );
  }
}

class EqualizerSection extends StatelessWidget {
  const EqualizerSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Equalizer Section - Coming Soon'),
    );
  }
}

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Settings Section - Coming Soon'),
    );
  }
}

// Supporting Pages
class AIAssistantBottomSheet extends StatelessWidget {
  const AIAssistantBottomSheet({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: const Center(
        child: Text('AI Assistant'),
      ),
    );
  }
}

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: const Center(
        child: Text('User Profile'),
      ),
    );
  }
}

// Animated Particles Background
class AnimatedParticlesBackground extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  
  const AnimatedParticlesBackground({
    super.key,
    required this.controller,
    required this.color,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(); // Placeholder - implement particle animation
  }
}