import 'package:flutter_xhs/common/utils/public_utils.dart';
import 'package:flutter_xhs/pages/video_page/video_controller.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  RxInt currentIndex = 0.obs;
  RxBool isDrawerOpen = false.obs;
  
  // Track last visited pages for better UX
  final List<int> _pageHistory = [];

  @override
  void onInit() {
    super.onInit();
    _pageHistory.add(0);
  }

  void onChangePage(int index) {
    // Don't do anything if clicking the same page
    if (currentIndex.value == index) {
      _handleSamePageTap(index);
      return;
    }

    // Add to history
    _pageHistory.add(index);
    if (_pageHistory.length > 10) {
      _pageHistory.removeAt(0);
    }

    // Update current index
    currentIndex.value = index;
    
    // Handle page-specific logic
    _handlePageLogic(index);
  }

  void _handleSamePageTap(int index) {
    // Scroll to top or refresh when tapping same page
    switch (index) {
      case 0: // Home
        print("Refresh home feed");
        break;
      case 1: // Videos
        print("Scroll to top of videos");
        break;
      case 2: // Music
        print("Refresh music page");
        break;
      case 3: // Community
        print("Refresh community");
        break;
      case 4: // Profile
        print("Scroll to top of profile");
        break;
    }
  }

  void _handlePageLogic(int index) {
    switch (index) {
      case 0: // Home
        PublicUtils.setStatusBarDark();
        _pauseVideo();
        print("Home page opened");
        break;
        
      case 1: // Videos
        PublicUtils.setStatusBarLight();
        _playVideo();
        print("Video page opened - playback started");
        break;
        
      case 2: // Music
        PublicUtils.setStatusBarDark();
        _pauseVideo();
        print("Music page opened");
        break;
        
      case 3: // Community
        PublicUtils.setStatusBarDark();
        _pauseVideo();
        print("Community page opened");
        break;
        
      case 4: // Profile
        PublicUtils.setStatusBarDark();
        _pauseVideo();
        print("Profile page opened");
        break;
    }
  }

  void _playVideo() {
    try {
      if (Get.isRegistered<VideoController>()) {
        final videoController = Get.find<VideoController>();
        if (videoController.videos.isNotEmpty) {
          videoController.currentVideo.controller?.play();
        }
      }
    } catch (e) {
      print("Video controller not found: $e");
    }
  }

  void _pauseVideo() {
    try {
      if (Get.isRegistered<VideoController>()) {
        final videoController = Get.find<VideoController>();
        if (videoController.videos.isNotEmpty) {
          videoController.currentVideo.controller?.pause();
        }
      }
    } catch (e) {
      print("Video controller not found: $e");
    }
  }

  bool canGoBack() {
    return _pageHistory.length > 1;
  }

  void goBack() {
    if (canGoBack()) {
      _pageHistory.removeLast();
      final previousIndex = _pageHistory.last;
      currentIndex.value = previousIndex;
      _handlePageLogic(previousIndex);
    }
  }

  void toggleDrawer() {
    isDrawerOpen.value = !isDrawerOpen.value;
  }

  @override
  void onClose() {
    _pauseVideo();
    super.onClose();
  }
}