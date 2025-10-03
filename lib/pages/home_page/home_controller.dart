import 'package:flutter_xhs/common/utils/public_utils.dart';
import 'package:flutter_xhs/pages/video_page/video_controller.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  RxInt currentIndex = 0.obs;

  void onChangePage(int index) {
    // ALWAYS update the current index first
    currentIndex.value = index;
    
    // Then handle specific page logic
    if (index == 2) {
      // Music page logic
      print("Music page opened");
      PublicUtils.setStatusBarDark(); // Set appropriate status bar for music page
    } else {
      // Handle video controller logic for other pages
      if (Get.find<VideoController>().videos.isNotEmpty) {
        if (index == 1) {
          print("Video playback");
          PublicUtils.setStatusBarLight();
          Get.find<VideoController>().currentVideo.controller?.play();
        } else {
          print("Video paused");
          PublicUtils.setStatusBarDark();
          Get.find<VideoController>().currentVideo.controller?.pause();
        }
      }
    }
  }
}