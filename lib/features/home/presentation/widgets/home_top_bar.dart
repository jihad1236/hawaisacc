import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/controller/home_controller.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, required this.controller, required this.isDark});

  final HomeController controller;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor = isDark
        ? const Color(0xFF9FB0CA)
        : const Color(0xFF475B7D);

    return Obx(() {
      if (controller.isLoading.value) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 130.w, height: 16.h, radius: 6.r),
                  SizedBox(height: 8.h),
                  ShimmerBox(width: 210.w, height: 28.h, radius: 8.r),
                  SizedBox(height: 6.h),
                  ShimmerBox(width: 240.w, height: 14.h, radius: 6.r),
                ],
              ),
            ),
            ShimmerBox(width: 44.w, height: 44.w, shape: BoxShape.circle),
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${controller.greeting.value}! 👋',
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: navyColor,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "Let's get moving!",
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w800,
                    color: navyColor,
                    letterSpacing: -0.5,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Every step takes you closer to your goals.',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: mutedColor,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: _onProfileTap,
            child: _buildAvatar(controller, isDark),
          ),
        ],
      );
    });
  }

  void _onProfileTap() {
    if (Get.isRegistered<BottomNavigationController>()) {
      Get.find<BottomNavigationController>().changeTab(4);
    } else {
      Get.toNamed(AppRoute.getProfileScreen());
    }
  }

  Widget _buildAvatar(HomeController controller, bool isDark) {
    final profileImg = controller.profileImage.value;
    final hasImage = profileImg != null && profileImg.trim().isNotEmpty;

    if (hasImage) {
      return Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF1074DC).withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: _formatImageUrl(profileImg),
            width: 44.w,
            height: 44.w,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                ShimmerBox(width: 44.w, height: 44.w, shape: BoxShape.circle),
            errorWidget: (context, url, error) => _buildInitialsAvatar(isDark),
          ),
        ),
      );
    }

    return _buildInitialsAvatar(isDark);
  }

  Widget _buildInitialsAvatar(bool isDark) {
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF1E2D45) : const Color(0xFFE0EEFC),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        color: const Color(0xFF1074DC),
        size: 24.sp,
      ),
    );
  }

  String _formatImageUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.startsWith('http://')) {
      return trimmed.replaceFirst('http://', 'https://');
    }
    return trimmed;
  }
}
