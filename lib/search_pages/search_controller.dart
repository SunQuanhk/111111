import 'package:flutter/material.dart';
import 'package:flutter_xhs/api/api_client.dart';
import 'package:flutter_xhs/models/card_data.dart';
import 'package:get/get.dart';

class SearchController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  
  List<CardData> searchResults = [];
  List<String> recentSearches = [];
  bool isSearching = false;
  String searchQuery = '';
  
  final List<String> trendingSearches = [
    '#Fashion',
    '#Travel',
    '#Food',
    '#Beauty',
    '#Fitness',
    '#Photography',
    '#Art',
    '#Tech',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadRecentSearches();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void search(String query) async {
    if (query.trim().isEmpty) return;
    
    searchQuery = query;
    isSearching = true;
    update();

    try {
      // Add to recent searches
      if (!recentSearches.contains(query)) {
        recentSearches.insert(0, query);
        if (recentSearches.length > 10) {
          recentSearches.removeLast();
        }
        _saveRecentSearches();
      }

      // Simulate search API call
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Get all data and filter based on search query
      final allData = await ApiClient().getIndexData();
      searchResults = allData.where((item) {
        final queryLower = query.toLowerCase();
        return item.content.toLowerCase().contains(queryLower) ||
               item.nickname.toLowerCase().contains(queryLower);
      }).toList();

      isSearching = false;
      update();
    } catch (e) {
      isSearching = false;
      update();
      Get.snackbar(
        'Error',
        'Search failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removeRecentSearch(String search) {
    recentSearches.remove(search);
    _saveRecentSearches();
    update();
  }

  void clearRecentSearches() {
    recentSearches.clear();
    _saveRecentSearches();
    update();
  }

  void _loadRecentSearches() {
    // In a real app, load from local storage
    // For now, just use empty list
    recentSearches = [];
  }

  void _saveRecentSearches() {
    // In a real app, save to local storage
    // For now, just keep in memory
  }
}