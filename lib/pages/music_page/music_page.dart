// lib/pages/music_page/music_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_xhs/pages/mine_page/mine_page.dart';

import 'package:get/get.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'song_model.dart';
import 'audio_provider.dart';
import 'carousel_section.dart';
import 'mini_player.dart';
import 'full_player_page.dart';
import 'search_music_page.dart';
import 'sections.dart';
import 'equalizer_widget.dart';
import 'lyrics_overlay.dart';
import 'social_features.dart';
import 'sleep_timer.dart';
import 'music_section.dart';
import 'user_preferences.dart';

// Providers
final userPreferencesProvider = StateNotifierProvider<UserPreferencesNotifier, UserPreferences>(
  (ref) => UserPreferencesNotifier(),
);

final currentSectionProvider = StateProvider<MusicSection>((ref) => MusicSection.forYou);

final miniPlayerExpandedProvider = StateProvider<bool>((ref) => false);

final lyricsEnabledProvider = StateProvider<bool>((ref) => false);

final sleepTimerProvider = StateNotifierProvider<SleepTimerNotifier, Duration?>(
  (ref) => SleepTimerNotifier(),
);

class MusicPage extends ConsumerStatefulWidget {
  const MusicPage({super.key});

  @override
  ConsumerState<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends ConsumerState<MusicPage> 
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _backgroundAnimationController;
  late AnimationController _drawerAnimationController;
  
  @override
  void initState() {
    super.initState();
    _backgroundAnimationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _drawerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    // Initialize user preferences
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userPreferencesProvider.notifier).loadPreferences();
    });
  }
  
  @override
  void dispose() {
    _backgroundAnimationController.dispose();
    _drawerAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentSection = ref.watch(currentSectionProvider);
    final userPrefs = ref.watch(userPreferencesProvider);
    final lyricsEnabled = ref.watch(lyricsEnabledProvider);
    final audio = ref.watch(audioControllerProvider);
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: AnimatedBuilder(
        animation: _backgroundAnimationController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: _buildAnimatedGradient(isDark, audio.currentSong),
            ),
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: Colors.transparent,
              extendBodyBehindAppBar: true,
              appBar: _buildAppBar(context, currentSection),
              drawer: EnhancedMusicDrawer(
                animationController: _drawerAnimationController,
                onOpen: () => _drawerAnimationController.forward(),
                onClose: () => _drawerAnimationController.reverse(),
              ),
              body: Stack(
                children: [
                  // Animated background particles
                  if (userPrefs.animatedBackground)
                    AnimatedParticlesBackground(
                      controller: _backgroundAnimationController,
                      color: _getCurrentAccentColor(audio.currentSong),
                    ),
                  
                  // Main content with safe area
                  SafeArea(
                    bottom: false,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      child: KeyedSubtree(
                        key: ValueKey(currentSection),
                        child: _buildContent(currentSection),
                      ),
                    ),
                  ),
                  
                  // Lyrics overlay
                  if (lyricsEnabled && audio.currentSong != null)
                    LyricsOverlay(song: audio.currentSong!),
                  
                  // Enhanced mini player with gestures
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildEnhancedMiniPlayer(),
                  ),
                  
                  // Sleep timer indicator
                  if (ref.watch(sleepTimerProvider) != null)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 56,
                      right: 16,
                      child: const SleepTimerIndicator(),
                    ),
                ],
              ),
              
              // Floating action buttons
              floatingActionButton: _buildFloatingActions(context),
            ),
          );
        },
      ),
    );
  }
  
  PreferredSizeWidget _buildAppBar(BuildContext context, MusicSection section) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: AnimatedIcon(
          icon: AnimatedIcons.menu_close,
          progress: _drawerAnimationController,
        ),
        onPressed: () {
          if (_scaffoldKey.currentState!.isDrawerOpen) {
            _scaffoldKey.currentState!.closeDrawer();
          } else {
            _scaffoldKey.currentState!.openDrawer();
          }
        },
      ),
      title: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 300),
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
          fontWeight: FontWeight.bold,
        ),
        child: Text(section.title),
      ),
      actions: [
        // AI Assistant
        IconButton(
          icon: const Icon(Icons.auto_awesome),
          onPressed: () => _showAIAssistant(context),
          tooltip: 'AI Music Assistant',
        ),
        
        // Global search
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => Get.to(
            () => const EnhancedSearchMusicPage(),
            transition: Transition.cupertino,
          ),
        ),
        
        // User profile
       Padding(
  padding: const EdgeInsets.only(right: 8.0),
  child: GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const MinePage()),
      );
    },
    child: CircleAvatar(
      radius: 16,
      backgroundImage: NetworkImage(
        ref.read(userPreferencesProvider).avatarUrl,
      ),
          ),
        ),
      ),
    ], // Close the actions array
  ); // Close the AppBar
} // Close the method
  
  LinearGradient _buildAnimatedGradient(bool isDark, Song? currentSong) {
    final progress = _backgroundAnimationController.value;
    final hue = (progress * 360) % 360;
    
    if (currentSong != null && currentSong.albumArt != null) {
      // Use dominant colors from album art
      return LinearGradient(
        begin: Alignment(
          math.cos(progress * 2 * math.pi),
          math.sin(progress * 2 * math.pi),
        ),
        end: Alignment(
          -math.cos(progress * 2 * math.pi),
          -math.sin(progress * 2 * math.pi),
        ),
        colors: [
          HSLColor.fromAHSL(1, hue, 0.5, isDark ? 0.1 : 0.9).toColor(),
          HSLColor.fromAHSL(1, (hue + 60) % 360, 0.5, isDark ? 0.2 : 0.95).toColor(),
          HSLColor.fromAHSL(1, (hue + 120) % 360, 0.5, isDark ? 0.15 : 0.92).toColor(),
        ],
      );
    }
    
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark 
        ? [const Color(0xFF0E0E10), const Color(0xFF1B1B1F), const Color(0xFF2A1B3E)]
        : [Colors.grey[100]!, Colors.white, const Color(0xFFF0E6FF)],
    );
  }
  
  Widget _buildContent(MusicSection section) {
    switch (section) {
      case MusicSection.forYou:
        return const ForYouSection();
      case MusicSection.charts:
        return const ChartsSection();
      case MusicSection.newReleases:
        return const NewReleasesSection();
      case MusicSection.genres:
        return const GenresSection();
      case MusicSection.playlists:
        return const PlaylistsSection();
      case MusicSection.radio:
        return const RadioSection();
      case MusicSection.aiMixes:
        return const AIMixesSection();
      case MusicSection.downloads:
        return const DownloadsSection();
      case MusicSection.queue:
        return const QueueSection();
      case MusicSection.history:
        return const HistorySection();
      case MusicSection.equalizer:
        return const EqualizerSection();
      case MusicSection.settings:
        return const SettingsSection();
      default:
        return const ForYouSection();
    }
  }
  
  Widget _buildEnhancedMiniPlayer() {
    return Consumer(
      builder: (context, ref, _) {
        final audio = ref.watch(audioControllerProvider);
        final isExpanded = ref.watch(miniPlayerExpandedProvider);
        
        if (audio.currentSong == null) return const SizedBox.shrink();
        
        return GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta! < -10) {
              // Swipe up - open full player
              Get.to(() => FullPlayerPage(song: audio.currentSong!));
            } else if (details.primaryDelta! > 10 && isExpanded) {
              // Swipe down - collapse mini player
              ref.read(miniPlayerExpandedProvider.notifier).state = false;
            }
          },
          onTap: () {
            if (!isExpanded) {
              Get.to(() => FullPlayerPage(song: audio.currentSong!));
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isExpanded ? 180 : 72,
            child: MiniPlayerWidget(
              audio: audio,
              isExpanded: isExpanded,
              onToggleExpand: () {
                ref.read(miniPlayerExpandedProvider.notifier).state = !isExpanded;
              },
            ),
          ),
        );
      },
    );
  }
  
  Widget? _buildFloatingActions(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    if (audio.currentSong == null) return null;
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Lyrics toggle
        FloatingActionButton.small(
          heroTag: 'lyrics',
          onPressed: () {
            ref.read(lyricsEnabledProvider.notifier).state = 
              !ref.read(lyricsEnabledProvider);
          },
          child: Icon(
            ref.watch(lyricsEnabledProvider) ? Icons.lyrics : Icons.lyrics_outlined,
          ),
        ),
        const SizedBox(height: 8),
        
        // Social features
        FloatingActionButton.small(
          heroTag: 'social',
          onPressed: () => _showSocialFeatures(context),
          child: const Icon(Icons.people),
        ),
        const SizedBox(height: 80), // Space for mini player
      ],
    );
  }
  
  Color _getCurrentAccentColor(Song? song) {
    // Extract dominant color from album art or use default
    return song?.accentColor ?? Theme.of(context).colorScheme.primary;
  }
  
  void _showAIAssistant(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AIAssistantBottomSheet(),
    );
  }
  
  void _showUserProfile(BuildContext context) {
    Get.to(() => const UserProfilePage());
  }
  
  void _showSocialFeatures(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SocialFeaturesBottomSheet(),
    );
  }
}

// Enhanced Drawer with animations
class EnhancedMusicDrawer extends ConsumerWidget {
  final AnimationController animationController;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  
  const EnhancedMusicDrawer({
    super.key,
    required this.animationController,
    required this.onOpen,
    required this.onClose,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width * 0.78;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentSection = ref.watch(currentSectionProvider);
    
    onOpen();
    
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark 
                ? [
                    Colors.black.withOpacity(0.9),
                    Colors.purple.withOpacity(0.1),
                    Colors.black.withOpacity(0.9),
                  ]
                : [
                    Colors.white.withOpacity(0.95),
                    Colors.purple.withOpacity(0.05),
                    Colors.white.withOpacity(0.95),
                  ],
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            border: Border.all(
              color: isDark 
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
              width: 1,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Animated header
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        transform: Matrix4.rotationZ(
                          animationController.value * 0.1,
                        ),
                        child: Icon(
                          Icons.music_note,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Music',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Discover your sound',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Search bar in drawer
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search in menu...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: isDark 
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    ),
                    onChanged: (value) {
                      // Filter menu items
                    },
                  ),
                ),
                
                // Menu items with staggered animation
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    children: [
                      for (final section in MusicSection.values)
                        AnimatedBuilder(
                          animation: animationController,
                          builder: (context, child) {
                            final index = MusicSection.values.indexOf(section);
                            final delayedAnimation = Interval(
                              index * 0.05,
                              1.0,
                              curve: Curves.easeOutCubic,
                            ).transform(animationController.value);
                            
                            return Transform.translate(
                              offset: Offset(
                                (1 - delayedAnimation) * -50,
                                0,
                              ),
                              child: Opacity(
                                opacity: delayedAnimation,
                                child: _buildEnhancedDrawerItem(
                                  context,
                                  ref,
                                  section,
                                  currentSection == section,
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
                
                // Bottom actions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: isDark 
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () => _showAbout(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.help_outline),
                        onPressed: () => _showHelp(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.feedback_outlined),
                        onPressed: () => _showFeedback(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () => _handleLogout(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildEnhancedDrawerItem(
    BuildContext context,
    WidgetRef ref,
    MusicSection section,
    bool isActive,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            ref.read(currentSectionProvider.notifier).state = section;
            Navigator.pop(context);
            onClose();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isActive 
                ? LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.3),
                      Colors.purple.withOpacity(0.1),
                    ],
                  )
                : null,
              border: isActive 
                ? Border.all(
                    color: Colors.purple.withOpacity(0.5),
                    width: 1,
                  )
                : null,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.all(isActive ? 10 : 8),
                  decoration: BoxDecoration(
                    color: isActive 
                      ? Colors.purple 
                      : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    section.icon,
                    color: isActive ? Colors.white : Colors.grey,
                    size: isActive ? 24 : 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title,
                        style: TextStyle(
                          color: isActive ? Colors.purple : null,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      if (section.description != null)
                        Text(
                          section.description!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                if (section.badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      section.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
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
  
  void _showAbout(BuildContext context) {
    // Show about dialog
  }
  
  void _showHelp(BuildContext context) {
    // Show help dialog
  }
  
  void _showFeedback(BuildContext context) {
    // Show feedback dialog
  }
  
  void _handleLogout(BuildContext context) {
    // Handle logout
  }
}