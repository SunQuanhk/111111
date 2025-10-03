import 'package:get/get.dart';
import 'package:flutter_xhs/pages/home_page/home_page.dart';
import 'package:flutter_xhs/pages/mine_page/mine_page.dart';
import 'package:flutter_xhs/pages/video_page/video_page.dart';
import 'package:flutter_xhs/pages/mine_page/followers_page.dart';
import 'package:flutter_xhs/pages/mine_page/following_page.dart';
import 'package:flutter_xhs/pages/mine_page/edit_profile_page.dart';
import 'package:flutter_xhs/pages/mine_page/settings_page.dart';
import 'package:flutter_xhs/pages/mine_page/market_page.dart';
import 'package:flutter_xhs/pages/mine_page/orders_page.dart';
import 'package:flutter_xhs/pages/mine_page/shopping_cart_page.dart';
import 'package:flutter_xhs/pages/mine_page/create_post_page.dart';

class Routes {
  static final getPages = [
    GetPage(
      name: '/home',
      page: () => HomePage(),
    ),
    GetPage(
      name: '/video',
      page: () => VideoPage(),
    ),
    GetPage(
      name: '/profile',
      page: () => MinePage(),
    ),
    GetPage(
      name: '/followers',
      page: () => FollowersPage(),
    ),
    GetPage(
      name: '/following',
      page: () => FollowingPage(),
    ),
    GetPage(
      name: '/editProfile',
      page: () => EditProfilePage(
        profile: Get.arguments['profile'],
        onSave: Get.arguments['onSave'], userData: {},
      ),
    ),
    GetPage(
      name: '/settings',
      page: () => SettingsPage(),
    ),
    GetPage(
      name: '/market',
      page: () => MarketPage(),
    ),
    GetPage(
      name: '/orders',
      page: () => OrdersPage(),
    ),
    GetPage(
      name: '/cart',
      page: () => ShoppingCartPage(),
    ),
    GetPage(
      name: '/createPost',
      page: () => CreatePostPage(),
    ),
  ];
}