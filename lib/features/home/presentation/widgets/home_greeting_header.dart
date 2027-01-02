import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/home/controller/home_controller.dart';

/// Greeting Header: "Good morning! / What would you like to do today?"
class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.controller,
    required this.isDark,
  });

  final HomeController controller;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          final greeting = controller.greeting.value.trim();
          final title = greeting.isNotEmpty ? '$greeting!' : 'Good morning!';

          return Text(
            title,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkText : AppColors.lightText,
              letterSpacing: -0.4,
              height: 1.2,
            ),
          );
        }),
        SizedBox(height: 6.h),
        Text(
          'What would you like to do today?',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w400,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSubtle,
            letterSpacing: -0.2,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
