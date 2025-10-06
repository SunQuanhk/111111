import 'package:get/get.dart';
import 'package:flutter_xhs/constants/pages.dart';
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
import 'package:flutter_xhs/pages/init_page/init_page.dart';
import 'package:flutter_xhs/pages/index_page/index_page.dart';
import 'package:flutter_xhs/pages/index_page/index_detail_page/index_detail_page.dart';
import 'package:flutter_xhs/search_pages/search_page.dart';

class Routes {
  static final getPages = [
    GetPage(name: Pages.init, page: () => InitPage()),
    GetPage(name: Pages.index, page: () => IndexPage()),
    GetPage(
  name: "/index/detail",  // Hardcoded - don't use Pages.indexDetail
  page: () => IndexDetailPage(),
), 
    GetPage(name: Pages.search, page: () => SearchPage()),
    GetPage(name: Pages.home, page: () => HomePage()),
    GetPage(name: Pages.video, page: () => VideoPage()),
    GetPage(name: Pages.mine, page: () => MinePage()),
    GetPage(name: Pages.followers, page: () => FollowersPage()),
    GetPage(name: Pages.following, page: () => FollowingPage()),
    GetPage(
      name: Pages.editProfile,
      page: () => EditProfilePage(
        profile: Get.arguments?['profile'] ?? {},
        onSave: Get.arguments?['onSave'] ?? (_) {},
        userData: {},
      ),
    ),
    GetPage(name: Pages.settings, page: () => SettingsPage()),
    GetPage(name: Pages.market, page: () => MarketPage()),
    GetPage(name: Pages.orders, page: () => OrdersPage()),
    GetPage(name: Pages.cart, page: () => ShoppingCartPage()),
    GetPage(name: Pages.createPost, page: () => CreatePostPage()),
  ];
}