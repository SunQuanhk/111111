import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_xhs/common/utils/date_utils.dart';
import 'package:flutter_xhs/constants/color_plate.dart';
import 'package:flutter_xhs/pages/index_page/index_detail_page/index_detail_controller.dart';
import 'package:get/get.dart';

class IndexDetailPage extends StatelessWidget {
  IndexDetailPage({Key? key}) : super(key: key);
  final IndexDetailController controller = Get.put(IndexDetailController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<IndexDetailController>(builder: (_) {
      if (controller.isLoading) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: ColorPlate.primary),
          ),
        );
      } else if (controller.isFail || controller.cardDetailData == null) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.grey),
                const SizedBox(height: 20),
                const Text(
                  "Failed to load data",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Please check your connection and try again",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorPlate.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        );
      }
      
      // At this point, cardDetailData is guaranteed to be non-null
      final data = controller.cardDetailData!;
      
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Get.back(),
          ),
          title: Row(
            children: [
              ClipOval(
                child: Image.network(
                  data.avatar,
                  width: 35,
                  height: 35,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 35,
                      height: 35,
                      color: Colors.grey[300],
                      child: const Icon(Icons.person),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  data.nickname,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ],
          ),
          actions: [
            GestureDetector(
              onTap: controller.toggleFollow,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(
                    side: BorderSide(color: ColorPlate.primary),
                  ),
                  color: controller.isFollowing ? ColorPlate.primary : Colors.white,
                ),
                child: Text(
                  controller.isFollowing ? "Following" : "Follow",
                  style: TextStyle(
                    color: controller.isFollowing ? Colors.white : ColorPlate.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 14),
              child: GestureDetector(
                onTap: controller.sharePost,
                child: Image.asset("assets/images/share.png", width: 20, height: 20),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    buildImageSwiper(data),
                    buildContent(data),
                    buildComment(),
                  ],
                ),
              ),
              buildBottom(data),
            ],
          ),
        ),
      );
    });
  }

  Widget buildImageSwiper(data) {
    return SizedBox(
      height: Get.height * 2 / 3,
      child: Swiper(
        itemBuilder: (BuildContext context, int index) {
          return Image.network(
            data.images[index],
            width: Get.width,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, size: 100, color: Colors.grey),
              );
            },
          );
        },
        loop: data.images.length > 1,
        itemCount: data.images.length,
        indicatorLayout: PageIndicatorLayout.SCALE,
        pagination: SwiperPagination(
          builder: DotSwiperPaginationBuilder(
            activeColor: ColorPlate.primary,
            color: ColorPlate.grey.withOpacity(0.5),
            size: 8,
            activeSize: 10,
          ),
        ),
      ),
    );
  }

  Widget buildContent(data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              data.content,
              style: const TextStyle(
                color: Color(0xff333333),
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: Color(0xff999999)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    "${data.date} · ${data.address}",
                    style: const TextStyle(color: Color(0xff999999), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const Divider(thickness: 0.5, height: 24)
        ],
      ),
    );
  }

  Widget buildComment() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${controller.commentList.length} Comments",
                style: const TextStyle(
                  color: ColorPlate.black6,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (controller.commentList.isNotEmpty)
                TextButton(
                  onPressed: controller.sortComments,
                  child: const Text(
                    "Sort",
                    style: TextStyle(color: ColorPlate.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (controller.commentList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      "No comments yet",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Be the first to share your thoughts!",
                      style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
            )
          else
            ...controller.commentList.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: ClipOval(
                        child: Image.network(
                          e.avatar,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.person),
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(bottom: 14),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: ColorPlate.grey, width: 0.5),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.nickname,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          color: ColorPlate.black3,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                        text: e.content,
                                        children: [
                                          if (e.address.isNotEmpty)
                                            TextSpan(
                                              text: "  📍${e.address}",
                                              style: const TextStyle(
                                                color: ColorPlate.black9,
                                                fontSize: 12,
                                              ),
                                            ),
                                          TextSpan(
                                            text: "  ${SDateUtils.formatDate(e.createDate)}",
                                            style: const TextStyle(
                                              color: ColorPlate.black9,
                                              fontSize: 12,
                                            ),
                                          ),
                                          TextSpan(
                                            text: "  Reply",
                                            style: const TextStyle(
                                              color: ColorPlate.primary,
                                              fontSize: 12,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                controller.replyToComment(e);
                                              },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => controller.likeComment(e.id),
                              child: Column(
                                children: [
                                  Icon(
                                    controller.isCommentLiked(e.id)
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: controller.isCommentLiked(e.id)
                                        ? ColorPlate.primary
                                        : Colors.grey,
                                    size: 18,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    e.like.toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: controller.isCommentLiked(e.id)
                                          ? ColorPlate.primary
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildBottom(data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.openCommentInput,
              child: Container(
                margin: const EdgeInsets.only(right: 12.0),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const ShapeDecoration(
                  shape: StadiumBorder(),
                  color: ColorPlate.background,
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Image.asset(
                        "assets/images/input.png",
                        width: 18,
                        height: 18,
                        color: ColorPlate.black9,
                      ),
                    ),
                    const Text(
                      "Share your thoughts...",
                      style: TextStyle(color: ColorPlate.black9, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildActionButton(
            icon: controller.isLiked ? Icons.favorite : Icons.favorite_border,
            count: data.like,
            color: controller.isLiked ? ColorPlate.primary : Colors.grey,
            onTap: controller.toggleLike,
          ),
          const SizedBox(width: 16),
          _buildActionButton(
            icon: controller.isFavorited ? Icons.star : Icons.star_border,
            count: data.fav,
            color: controller.isFavorited ? Colors.amber : Colors.grey,
            onTap: controller.toggleFavorite,
          ),
          const SizedBox(width: 16),
          _buildActionButton(
            icon: Icons.chat_bubble_outline,
            count: data.comment,
            color: Colors.grey,
            onTap: controller.openCommentInput,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required int count,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 2),
          Text(
            _formatCount(count),
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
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