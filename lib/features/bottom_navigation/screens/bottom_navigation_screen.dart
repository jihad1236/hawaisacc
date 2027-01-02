import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/presentation/screens/browse_workouts_screen.dart';
import 'package:hawiisaac/features/home/presentation/screens/home_simple_screen.dart';
import 'package:hawiisaac/features/profile/screens/profile_view.dart';
import 'package:hawiisaac/features/progress/presentation/screens/progress_screen.dart';
import 'package:hawiisaac/features/scan/presentation/screens/scan_equipment_view.dart';

class BottomNavigationScreen extends StatelessWidget {
  const BottomNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BottomNavigationController());

    return Scaffold(
      body: Obx(
        () => AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: KeyedSubtree(
            key: ValueKey<int>(controller.currentIndex),
            child: _getPage(controller.currentIndex),
          ),
        ),
      ),
      bottomNavigationBar: _WorkoutBottomNavBar(controller: controller),
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return const HomeSimpleScreen();
      case 1:
        return const BrowseWorkoutsScreen();
      case 2:
        return const ScanEquipmentView();
      case 3:
        return const ProgressView();
      case 4:
        return const ProfileView();
      default:
        return const HomeSimpleScreen();
    }
  }
}

class _WorkoutBottomNavBar extends StatelessWidget {
  const _WorkoutBottomNavBar({required this.controller});

  final BottomNavigationController controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Black bar with a yellow active tab in both themes.
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightPanel;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightPanel;
    final activeColor = AppColors.primaryColor;
    final inactiveColor = isDark
        ? AppColors.darkTextSubtle
        : AppColors.onPanelMuted;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF111111,
            ).withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: 6.h,
        bottom: bottomInset > 0 ? bottomInset : 10.h,
      ),
      child: Obx(() {
        final currentIndex = controller.currentIndex;
        final tabCount = controller.tabs.length;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: List.generate(tabCount, (index) {
                final tab = controller.tabs[index];
                final isActive = currentIndex == index;
                final color = isActive ? activeColor : inactiveColor;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => controller.onTabTapped(index),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? activeColor.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: AnimatedScale(
                              scale: isActive ? 1.1 : 1.0,
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutBack,
                              child: Icon(
                                isActive ? tab.activeIcon : tab.inactiveIcon,
                                size: 22.sp,
                                color: color,
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: color,
                            ),
                            child: Text(
                              tab.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: 3.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = constraints.maxWidth / tabCount;
                return Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    margin: EdgeInsets.only(
                      left: (tabWidth * currentIndex) + (tabWidth - 44.w) / 2,
                    ),
                    height: 2.5.h,
                    width: 44.w,
                    decoration: BoxDecoration(
                      color: activeColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }
}
