import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';

/// Placeholder shown while the exercise detail is loading.
class ExerciseDetailSkeleton extends StatelessWidget {
  const ExerciseDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: double.infinity, height: 40.h, radius: 12),
            SizedBox(height: 16.h),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ShimmerBox(
                width: double.infinity,
                height: double.infinity,
                radius: 18,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShimmerBox(width: 80.w, height: 30.h, radius: 20),
                SizedBox(width: 8.w),
                ShimmerBox(width: 90.w, height: 30.h, radius: 20),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) SizedBox(width: 10.w),
                  Expanded(
                    child: ShimmerBox(
                      width: double.infinity,
                      height: 76.h,
                      radius: 16,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 16.h),
            ShimmerBox(width: double.infinity, height: 120.h, radius: 20),
            const Spacer(),
            ShimmerBox(width: double.infinity, height: 50.h, radius: 26),
          ],
        ),
      ),
    );
  }
}
