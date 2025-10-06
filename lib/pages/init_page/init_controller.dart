import 'package:get/get.dart';
import 'package:flutter_xhs/constants/pages.dart';

class InitController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  void _initialize() async {
    await Future.delayed(const Duration(seconds: 2));
    Get.offAllNamed(Pages.index);
  }
}