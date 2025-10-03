// lib/pages/music_page/sections/ai_mixes_section.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class AIMixesSection extends ConsumerStatefulWidget {
  const AIMixesSection({super.key});

  @override
  ConsumerState<AIMixesSection> createState() => _AIMixesSectionState();
}

class _AIMixesSectionState extends ConsumerState<AIMixesSection> {
  bool isGenerating = false;

  final List<AIMix> aiMixes = [
    AIMix(
      title: 'Discovery Weekly',
      subtitle: 'New music tailored to your taste',
      color: Colors.purple,
      icon: Icons.explore,
      meta: 'Every Monday',
    ),
    AIMix(
      title: 'Time Machine',
      subtitle: 'Rediscover your past favorites',
      color: Colors.blue,
      icon: Icons.history,
      meta: 'Updated daily',
    ),
    AIMix(
      title: 'Mood Booster',
      subtitle: 'Songs to lift your spirits',
      color: Colors.orange,
      icon: Icons.mood,
      meta: 'Based on your mood',
    ),
    AIMix(
      title: 'Focus Flow',
      subtitle: 'Music for deep concentration',
      color: Colors.green,
      icon: Icons.psychology,
      meta: 'Adaptive BPM',
    ),
    AIMix(
      title: 'Sleep Stories',
      subtitle: 'Ambient sounds for better sleep',
      color: Colors.indigo,
      icon: Icons.bedtime,
      meta: 'Nightly refresh',
    ),
    AIMix(
      title: 'Workout Beast',
      subtitle: 'High-energy tracks for exercise',
      color: Colors.red,
      icon: Icons.fitness_center,
      meta: 'Match your heart rate',
    ),
  ];

  Future<void> _generateNewMix() async {
    if (isGenerating) return;
    setState(() => isGenerating = true);

    // simulate some work (e.g., calling your AI backend)
    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    setState(() => isGenerating = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✨ New AI Mix generated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gridCrossAxisCount = MediaQuery.of(context).size.width < 700 ? 2 : 3;
    final gridChildAspect =
        MediaQuery.of(context).size.width < 700 ? 1.05 : 1.25;

    return CustomScrollView(
      slivers: [
        // Header with Lottie BG
        SliverToBoxAdapter(
          child: Container(
            height: 200,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.shade400,
                  Colors.deepPurple.shade600,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                // Animated background (with graceful fallback)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _LottieBg(
                      url:
                          'https://assets.lottiefiles.com/packages/lf20_qp1q7mct.json',
                    ),
                  ),
                ),
                // Foreground content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: _HeaderTexts(),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _generateNewMix,
                        icon: isGenerating
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.deepPurple,
                                  ),
                                ),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          isGenerating ? 'Generating...' : 'Generate New Mix',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Section title
        SliverToBoxAdapter(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Your AI Mixes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),

        // Grid of mixes
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridCrossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: gridChildAspect,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final mix = aiMixes[index];
                return _AIMixCard(mix: mix);
              },
              childCount: aiMixes.length,
            ),
          ),
        ),
      ],
    );
  }
}

/// Simple model
class AIMix {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final String meta;

  const AIMix({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.meta,
  });
}

/// Header text block
class _HeaderTexts extends StatelessWidget {
  const _HeaderTexts();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'AI Music Assistant',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Let AI create the perfect playlist for you',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

/// Lottie background with error/placeholder handling
class _LottieBg extends StatelessWidget {
  final String url;
  const _LottieBg({required this.url});

  @override
  Widget build(BuildContext context) {
    return Lottie.network(
      url,
      fit: BoxFit.cover,
      // Prevent layout jumps if it fails to load
      errorBuilder: (context, error, stack) => Container(
        color: Colors.black.withOpacity(0.15),
      ),
      // If you want to avoid autoplay: add options
      // options: LottieOptions(enableApplyingOpacityToLayers: true),
    );
  }
}

/// Single card for a mix
class _AIMixCard extends StatelessWidget {
  final AIMix mix;
  const _AIMixCard({required this.mix});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening "${mix.title}"')),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: onSurface.withOpacity(0.06),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // icon badge
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: mix.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(mix.icon, color: mix.color),
              ),
              const SizedBox(height: 12),
              Text(
                mix.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                mix.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: onSurface.withOpacity(0.7),
                    ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 16, color: mix.color),
                  const SizedBox(width: 6),
                  Text(
                    mix.meta,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: onSurface.withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
