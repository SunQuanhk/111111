import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'modern_auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;

  // Store controllers
  final List<VideoPlayerController?> _controllers = [null, null, null, null];
  final List<bool> _hasError = [false, false, false, false];

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: "Welcome to Leking",
      description:
          "Discover a new way to connect to LEBRON, share LEBRON, and be part of a LEBRON community built just for you.",
      videoPath: "assets/videos/1.mp4",
      backgroundColor: const Color(0xFF1a1a1a),
    ),
    OnboardingData(
      title: "Come along with \"Us\" Capture & Share our King LEBRON",
      description:
          "Post photos, videos, and stories that reflect your world. Let your friends and followers see life through your eyes especially Lebron Jamessssssssssssssssssssssssss",
      videoPath: "assets/videos/2.mp4",
      backgroundColor: const Color(0xFF2d4a22),
    ),
    OnboardingData(
      title: "Find Your People",
      description:
          "Join communities, explore trends, and connect with people who share your vibe and passions for The GOAT Lebron James.",
      videoPath: "assets/videos/3.mp4",
      backgroundColor: const Color(0xFF4a6741),
    ),
    OnboardingData(
      title: "Ready to Dive In?",
      description:
          "Your journey starts here. Connect, create, and enjoy a social space made for you.",
      videoPath: "assets/videos/4.mp4",
      backgroundColor: const Color(0xFF6366f1),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // Initialize first video immediately
    _initializeVideo(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _controllers) {
      controller?.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeVideo(int index) async {
    if (index < 0 || index >= _pages.length) return;
    if (_controllers[index] != null) {
      debugPrint('Video $index already initialized, skipping');
      return;
    }

    try {
      debugPrint('🎬 Starting initialization for video $index: ${_pages[index].videoPath}');
      
      final controller = VideoPlayerController.asset(_pages[index].videoPath);
      
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);

      if (mounted) {
        setState(() {
          _controllers[index] = controller;
          _hasError[index] = false;
        });
        
        debugPrint('✅ Video $index initialized successfully - isInitialized: ${controller.value.isInitialized}');
        
        // Play if this is the current page
        if (index == _currentIndex) {
          await controller.play();
          debugPrint('▶️ Playing video $index (current page)');
        }
      }
    } catch (e, stackTrace) {
      debugPrint('❌ ERROR initializing video $index: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          _hasError[index] = true;
        });
      }
    }
  }

  void _onPageChanged(int index) {
    debugPrint('📄 Page changed to $index');
    
    setState(() {
      _currentIndex = index;
    });

    // Initialize current video if not already done
    if (_controllers[index] == null) {
      debugPrint('⏳ Video $index not initialized yet, initializing now...');
      _initializeVideo(index);
    }
    
    // Initialize next video in background
    if (index + 1 < _pages.length && _controllers[index + 1] == null) {
      debugPrint('⏳ Preloading video ${index + 1}');
      _initializeVideo(index + 1);
    }

    // Manage playback for all videos
    for (int i = 0; i < _controllers.length; i++) {
      final controller = _controllers[i];
      if (controller != null && controller.value.isInitialized) {
        if (i == index) {
          controller.play();
          debugPrint('▶️ Playing video $i');
        } else {
          controller.pause();
          debugPrint('⏸️ Pausing video $i');
        }
      } else if (i == index && controller == null) {
        debugPrint('⚠️ Video $i is the current page but not initialized!');
      }
    }
  }

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _getStarted() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ModernAuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = _pages[_currentIndex].backgroundColor;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bg, bg.withOpacity(0.8), const Color(0xFF4338ca)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Onboarding",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: _getStarted,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Get started",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: OnboardingCard(
                        key: ValueKey('card_$index'),
                        data: _pages[index],
                        isActive: index == _currentIndex,
                        videoController: _controllers[index],
                        hasError: _hasError[index],
                      ),
                    );
                  },
                ),
              ),

              // Controls
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Indicators
                    Row(
                      children: List.generate(
                        _pages.length,
                        (i) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: i == _currentIndex ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _currentIndex
                                ? Colors.white
                                : Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    // Nav buttons
                    Row(
                      children: [
                        if (_currentIndex > 0)
                          IconButton(
                            onPressed: _previousPage,
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        if (_currentIndex < _pages.length - 1)
                          IconButton(
                            onPressed: _nextPage,
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.black,
                                size: 20,
                              ),
                            ),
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
    );
  }
}

class OnboardingCard extends StatelessWidget {
  final OnboardingData data;
  final bool isActive;
  final VideoPlayerController? videoController;
  final bool hasError;

  const OnboardingCard({
    Key? key,
    required this.data,
    required this.isActive,
    required this.videoController,
    required this.hasError,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool hasVideo = videoController != null && 
                          videoController!.value.isInitialized;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      transform: Matrix4.identity()
        ..scale(isActive ? 1.0 : 0.95)
        ..translate(0.0, isActive ? 0.0 : 12.0),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 20),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background - always show gradient, video on top if available
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    data.backgroundColor.withOpacity(0.3),
                    data.backgroundColor.withOpacity(0.8),
                    data.backgroundColor,
                  ],
                ),
              ),
            ),

            // Video layer (if available)
            if (hasVideo)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: videoController!.value.size.width,
                  height: videoController!.value.size.height,
                  child: VideoPlayer(videoController!),
                ),
              )
            else if (hasError)
              // Show error message if video failed to load
              Center(
                child: Container(
                  margin: const EdgeInsets.all(40),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.red.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.video_library_outlined,
                        color: Colors.white.withOpacity(0.8),
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Video Unavailable',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This video could not be loaded.\nPlease check the video file format.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (isActive && videoController != null && !videoController!.value.isInitialized)
              // Show loading indicator for current page if video is initializing
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading video...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

            // Gradient overlay - always present
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),

            // Text content
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  if (data.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      data.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final String videoPath;
  final Color backgroundColor;

  OnboardingData({
    required this.title,
    required this.description,
    required this.videoPath,
    required this.backgroundColor,
  });
}