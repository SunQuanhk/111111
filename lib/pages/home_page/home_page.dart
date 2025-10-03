import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:ui';
import 'home_controller.dart';
import 'package:flutter_xhs/pages/index_page/index_page.dart';
import 'package:flutter_xhs/pages/community_page/community_home_page.dart';
import 'package:flutter_xhs/pages/video_page/video_page.dart';
import 'package:flutter_xhs/pages/mine_page/mine_page.dart';
import 'package:flutter_xhs/pages/music_page/music_page.dart' as music;
class HomePage extends StatelessWidget {
  HomePage({Key? key}) : super(key: key);
  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        extendBody: true, // Makes content extend behind navbar
        drawer: const Drawer(),
        body: IndexedStack(
          index: homeController.currentIndex.value,
          children: [
            IndexPage(),
            VideoPage(), // Always show VideoPage
            music.MusicPage(), // Music page instead of empty widget
            CommunityHomePage(),
            MinePage(),
          ],
        ),
        bottomNavigationBar: _TikTokBottomBar(
          currentIndex: homeController.currentIndex.value,
          onTap: (i) => homeController.onChangePage(i),
        ),
      ),
    );
  }
}

// Music Page Widget
class MusicPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Music', 
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          )
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Color(0xFF6C5CE7).withOpacity(0.1),
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated music icon
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 1000),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.8 + (value * 0.2),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF667eea),
                            Color(0xFF764ba2),
                            Color(0xFFf093fb),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF6C5CE7).withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              
              SizedBox(height: 40),
              
              // Title
              Text(
                'Music Player',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              
              SizedBox(height: 15),
              
              // Subtitle
              Text(
                'Discover your favorite tunes',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              
              SizedBox(height: 50),
              
              // Music controls (placeholder)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _musicControlButton(Icons.skip_previous_rounded),
                  _musicControlButton(Icons.play_arrow_rounded, isMain: true),
                  _musicControlButton(Icons.skip_next_rounded),
                ],
              ),
              
              SizedBox(height: 40),
              
              // Coming soon text
              Container(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Color(0xFF6C5CE7).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Coming Soon...',
                  style: TextStyle(
                    color: Color(0xFF6C5CE7),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _musicControlButton(IconData icon, {bool isMain = false}) {
    return Container(
      width: isMain ? 70 : 55,
      height: isMain ? 70 : 55,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isMain 
            ? Color(0xFF6C5CE7).withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        border: Border.all(
          color: isMain 
              ? Color(0xFF6C5CE7).withOpacity(0.5)
              : Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        color: isMain ? Color(0xFF6C5CE7) : Colors.white70,
        size: isMain ? 35 : 25,
      ),
    );
  }
}

// Glassy Bottom Navigation Bar (NO BLACK)
class _TikTokBottomBar extends StatelessWidget {
  const _TikTokBottomBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  final int currentIndex;
  final ValueChanged<int> onTap;

  // Modern color scheme
  Color get _active => const Color(0xFF6C5CE7);
  Color get _inactive => Colors.white.withOpacity(0.7);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              // NO BLACK - only transparent with subtle white tint
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _homeButton(0),
                _exploreButton(1),
                _musicButton(2), // Special music button
                _favoriteButton(3),
                _profileButton(4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Home button - bounce animation
  Widget _homeButton(int index) {
    final selected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.bounceOut,
        width: 50,
        height: 50,
        transform: selected ? Matrix4.identity().scaled(1.1) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: selected ? _active.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Icon(
            Icons.home_rounded,
            size: selected ? 26 : 22,
            color: selected ? _active : _inactive,
          ),
        ),
      ),
    );
  }

  // Explore button - slide animation
  Widget _exploreButton(int index) {
    final selected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        width: 50,
        height: 50,
        transform: selected 
            ? (Matrix4.identity()..translate(0.0, -5.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: selected ? _active.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          boxShadow: selected ? [
            BoxShadow(
              color: _active.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ] : null,
        ),
        child: Center(
          child: Icon(
            Icons.explore_rounded,
            size: selected ? 26 : 22,
            color: selected ? _active : _inactive,
          ),
        ),
      ),
    );
  }

  // Music button - rotation and pulse animation
  Widget _musicButton(int index) {
    final selected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: selected ? _active.withOpacity(0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: selected 
              ? Border.all(color: _active.withOpacity(0.5), width: 2)
              : null,
        ),
        child: Center(
          child: AnimatedRotation(
            turns: selected ? 0.5 : 0,
            duration: const Duration(milliseconds: 600),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulsing effect when selected
                if (selected)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    width: selected ? 35 : 25,
                    height: selected ? 35 : 25,
                    decoration: BoxDecoration(
                      color: _active.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                Icon(
                  Icons.music_note_rounded,
                  size: selected ? 28 : 22,
                  color: selected ? _active : _inactive,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Favorite button - heart beat animation
  Widget _favoriteButton(int index) {
    final selected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: selected ? Colors.pink.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: AnimatedScale(
            scale: selected ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: selected ? 24 : 22,
              color: selected ? Colors.pink : _inactive,
            ),
          ),
        ),
      ),
    );
  }

  // Profile button - fade and glow animation
  Widget _profileButton(int index) {
    final selected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: selected ? _active.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(25), // Circular for profile
          boxShadow: selected ? [
            BoxShadow(
              color: _active.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
            )
          ] : null,
        ),
        child: Center(
          child: AnimatedOpacity(
            opacity: selected ? 1.0 : 0.7,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              Icons.person_rounded,
              size: selected ? 26 : 22,
              color: selected ? _active : _inactive,
            ),
          ),
        ),
      ),
    );
  }
}