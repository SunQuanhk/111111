// lib/pages/music_page/sections/for_you_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'carousel_section.dart';

class ForYouSection extends ConsumerStatefulWidget {
  const ForYouSection({super.key});
  
  @override
  ConsumerState<ForYouSection> createState() => _ForYouSectionState();
}

class _ForYouSectionState extends ConsumerState<ForYouSection> {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your personalized music experience',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Quick Picks Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                  children: [
                    _buildQuickPickCard('Daily Mix 1', Colors.purple),
                    _buildQuickPickCard('Liked Songs', Colors.green),
                    _buildQuickPickCard('Discovery', Colors.blue),
                    _buildQuickPickCard('Release Radar', Colors.orange),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Recently Played
              CarouselSection(
                title: 'Recently Played',
                query: FirebaseFirestore.instance
                  .collection('songs')
                  .limit(10),
                type: CarouselType.standard,
              ),
              
              // Made for You
              CarouselSection(
                title: 'Made for You',
                query: FirebaseFirestore.instance
                  .collection('songs')
                  .limit(10),
                type: CarouselType.hero,
              ),
              
              // Your Top Artists
              CarouselSection(
                title: 'Your Top Artists',
                query: FirebaseFirestore.instance
                  .collection('artists')
                  .limit(10),
                type: CarouselType.circle,
                isPlaylist: false,
              ),
              
              // Recommended Albums
              CarouselSection(
                title: 'Recommended Albums',
                query: FirebaseFirestore.instance
                  .collection('albums')
                  .limit(10),
                type: CarouselType.card,
              ),
              
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }
  
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
  
  Widget _buildQuickPickCard(String title, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(
                  Icons.play_circle_filled,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
