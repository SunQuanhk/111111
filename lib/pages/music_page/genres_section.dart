import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_xhs/pages/music_page/genre_detail_page.dart';
import 'package:flutter_xhs/pages/music_page/mood_playlist_page.dart';
import 'package:get/get.dart';
import 'genre_models.dart'; // ✅ Shared models

class GenresSection extends ConsumerStatefulWidget {
  const GenresSection({super.key});

  @override
  ConsumerState<GenresSection> createState() => _GenresSectionState();
}

class _GenresSectionState extends ConsumerState<GenresSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  String? selectedGenre;
  String? selectedMood;

  final List<Genre> genres = [
    Genre('Pop', Icons.star, Colors.pink, ['Happy', 'Energetic', 'Romantic']),
    Genre('Rock', Icons.electric_bolt, Colors.red, ['Aggressive', 'Classic', 'Alternative']),
    Genre('Hip Hop', Icons.mic, Colors.purple, ['Chill', 'Trap', 'Old School']),
    Genre('Electronic', Icons.computer, Colors.blue, ['House', 'Techno', 'Ambient']),
    Genre('Jazz', Icons.piano, Colors.orange, ['Smooth', 'Bebop', 'Fusion']),
    Genre('Classical', Icons.music_note, Colors.brown, ['Baroque', 'Romantic', 'Modern']),
    Genre('Country', Icons.grass, Colors.green, ['Traditional', 'Modern', 'Bluegrass']),
    Genre('R&B', Icons.favorite, Colors.deepPurple, ['Soul', 'Funk', 'Contemporary']),
    Genre('Latin', Icons.wb_sunny, Colors.amber, ['Reggaeton', 'Salsa', 'Bachata']),
    Genre('Metal', Icons.local_fire_department, Colors.grey, ['Heavy', 'Death', 'Progressive']),
    Genre('Indie', Icons.eco, Colors.teal, ['Folk', 'Rock', 'Pop']),
    Genre('K-Pop', Icons.star_border, Colors.pinkAccent, ['Dance', 'Ballad', 'Hip Hop']),
  ];

  final List<Mood> moods = [
    Mood('Happy', '😊', Colors.yellow),
    Mood('Sad', '😢', Colors.blue),
    Mood('Energetic', '⚡', Colors.orange),
    Mood('Relaxed', '😌', Colors.green),
    Mood('Romantic', '❤️', Colors.red),
    Mood('Focus', '🎯', Colors.purple),
    Mood('Party', '🎉', Colors.pink),
    Mood('Sleep', '😴', Colors.indigo),
    Mood('Workout', '💪', Colors.deepOrange),
    Mood('Study', '📚', Colors.cyan),
    Mood('Meditation', '🧘', Colors.teal),
    Mood('Road Trip', '🚗', Colors.lime),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Genres
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Browse by Genre',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final genre = genres[index];
                return AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    final delay = index * 0.05;
                    final animation = Interval(
                      delay,
                      1.0,
                      curve: Curves.easeOutBack,
                    ).transform(_animationController.value);

                    return Transform.scale(
                      scale: animation,
                      child: GenreCard(
                        genre: genre,
                        isSelected: selectedGenre == genre.name,
                        onTap: () {
                          setState(() => selectedGenre = genre.name);
                          _navigateToGenre(genre);
                        },
                      ),
                    );
                  },
                );
              },
              childCount: genres.length,
            ),
          ),
        ),

        // Moods
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Browse by Mood',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final mood = moods[index];
                return MoodCard(
                  mood: mood,
                  isSelected: selectedMood == mood.name,
                  onTap: () {
                    setState(() => selectedMood = mood.name);
                    _navigateToMood(mood);
                  },
                );
              },
              childCount: moods.length,
            ),
          ),
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
      ],
    );
  }

  void _navigateToGenre(Genre genre) {
    Get.to(() => GenreDetailPage(genre: genre));
  }

  void _navigateToMood(Mood mood) {
    Get.to(() => MoodPlaylistPage(mood: mood));
  }
}

// Cards
class GenreCard extends StatelessWidget {
  final Genre genre;
  final bool isSelected;
  final VoidCallback onTap;

  const GenreCard({
    super.key,
    required this.genre,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                genre.color.withOpacity(isSelected ? 0.8 : 0.6),
                genre.color.withOpacity(isSelected ? 0.6 : 0.4),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(genre.icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                genre.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MoodCard extends StatelessWidget {
  final Mood mood;
  final bool isSelected;
  final VoidCallback onTap;

  const MoodCard({
    super.key,
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: mood.color.withOpacity(isSelected ? 0.3 : 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: mood.color.withOpacity(isSelected ? 1 : 0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(mood.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(
                mood.name,
                style: TextStyle(
                  color: mood.color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
