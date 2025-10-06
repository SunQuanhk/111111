import 'package:flutter/material.dart';
import 'package:flutter_xhs/constants/color_plate.dart';
import 'package:flutter_xhs/constants/pages.dart';
import 'package:flutter_xhs/models/card_data.dart';
import 'package:get/get.dart';
import 'index_controller.dart';

class IndexPage extends StatelessWidget {
  IndexPage({Key? key}) : super(key: key);
  final IndexController controller = Get.put(IndexController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorPlate.background,
        body: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: GetBuilder<IndexController>(
                builder: (_) {
                  return TabBarView(
                    controller: controller.tabController,
                    children: [
                      buildFollowPage(),
                      buildDiscoverPage(),
                      buildShoppingPage(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => controller.openLocationPage(),
            child: Image.asset("assets/images/world.png", width: 30, height: 30),
          ),
          SizedBox(
            height: 30,
            width: 200,
            child: TabBar(
              labelColor: Colors.black,
              labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              unselectedLabelStyle: const TextStyle(fontSize: 14),
              dividerColor: Colors.transparent,
              indicatorColor: ColorPlate.primary,
              indicatorSize: TabBarIndicatorSize.label,
              controller: controller.tabController,
              tabs: const [
                Tab(text: "Follow"),
                Tab(text: "Discover"),
                Tab(text: "Shopping"),
              ],
            ),
          ),
          GestureDetector(
            onTap: controller.openSearchPage,
            child: Image.asset("assets/images/search.png", width: 30, height: 30),
          ),
        ],
      ),
    );
  }

  Widget buildFollowPage() {
    return GetBuilder<IndexController>(
      builder: (_) {
        if (controller.followData.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refreshFollowData,
            color: ColorPlate.primary,
            child: ListView(
              children: [
                SizedBox(
                  height: Get.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 80, color: Colors.grey[300]),
                        const SizedBox(height: 20),
                        Text(
                          'No follows yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Follow creators to see their content here',
                          style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshFollowData,
          color: ColorPlate.primary,
          child: GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: controller.followData.length,
            itemBuilder: (context, index) {
              return buildCardItem(controller.followData[index]);
            },
          ),
        );
      },
    );
  }

  Widget buildDiscoverPage() {
    return GetBuilder<IndexController>(
      builder: (_) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: ColorPlate.primary),
          );
        }
        if (controller.data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.explore_off, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 20),
                Text(
                  'No content available',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: controller.getIndexData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorPlate.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Refresh'),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          color: ColorPlate.primary,
          child: GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: controller.data.length,
            itemBuilder: (context, index) {
              return buildCardItem(controller.data[index]);
            },
          ),
        );
      },
    );
  }

  Widget buildShoppingPage() {
    return GetBuilder<IndexController>(
      builder: (_) {
        if (controller.shoppingData.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refreshShoppingData,
            color: ColorPlate.primary,
            child: ListView(
              children: [
                SizedBox(
                  height: Get.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300]),
                        const SizedBox(height: 20),
                        Text(
                          'Shopping Coming Soon',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Discover amazing products',
                          style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshShoppingData,
          color: ColorPlate.primary,
          child: GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: controller.shoppingData.length,
            itemBuilder: (context, index) {
              return buildCardItem(controller.shoppingData[index]);
            },
          ),
        );
      },
    );
  }

  Widget buildCardItem(CardData cardData) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print("🔍 Card tapped! ID: ${cardData.id}");
          controller.openIndexDetailPage(cardData.id);
        },
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  child: Stack(
                    children: [
                      Image.network(
                        cardData.cover,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                                color: ColorPlate.primary,
                              ),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.favorite, color: Colors.white, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                _formatCount(cardData.fav),
                                style: const TextStyle(color: Colors.white, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  cardData.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, height: 1.3),
                ),
              ),
              // Author info
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.network(
                        cardData.avatar,
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 20,
                            height: 20,
                            color: Colors.grey[300],
                            child: const Icon(Icons.person, size: 12),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6.0),
                        child: Text(
                          cardData.nickname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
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

  String _formatCount(int count) {
    if (count >= 10000) {
      return '${(count / 10000).toStringAsFixed(1)}w';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}