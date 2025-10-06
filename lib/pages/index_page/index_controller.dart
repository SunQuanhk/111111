import 'package:flutter/material.dart';
import 'package:flutter_xhs/api/api_client.dart';
import 'package:flutter_xhs/constants/pages.dart';
import 'package:flutter_xhs/models/card_data.dart';
import 'package:get/get.dart';

class IndexController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;
  List<CardData> data = [];
  List<CardData> followData = [];
  List<CardData> shoppingData = [];
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    tabController.addListener(_onTabChanged);
    getIndexData();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  void _onTabChanged() {
    if (tabController.index == 0 && followData.isEmpty) {
      getFollowData();
    } else if (tabController.index == 2 && shoppingData.isEmpty) {
      getShoppingData();
    }
  }

  void getIndexData() async {
    isLoading = true;
    update();
    
    try {
      final response = await ApiClient().getIndexData();
      data = response;
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      Get.snackbar(
        'Error',
        'Failed to load data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void getFollowData() async {
    try {
      final response = await ApiClient().getIndexData();
      followData = response.take(5).toList();
      update();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load follow data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void getShoppingData() async {
    try {
      final response = await ApiClient().getIndexData();
      shoppingData = response.where((item) => item.fav > 100).toList();
      update();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load shopping data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> refreshData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    getIndexData();
  }

  Future<void> refreshFollowData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    getFollowData();
  }

  Future<void> refreshShoppingData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    getShoppingData();
  }

  void openIndexDetailPage(int id) {
    print("🔍 Opening detail page for ID: $id");
    Get.toNamed(Pages.indexDetail, arguments: {"id": id});
  }

  void openLocationPage() {
    Get.snackbar(
      'Location',
      'Location feature coming soon',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

  void openSearchPage() {
    print("🔍 Opening search page");
    Get.toNamed(Pages.search);
  }
}