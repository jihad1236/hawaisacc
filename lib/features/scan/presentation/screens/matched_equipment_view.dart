import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/core/utils/helpers/secure_url.dart';
import 'package:hawiisaac/features/scan/controller/matched_equipment_controller.dart';

class MatchedEquipmentView extends StatelessWidget {
  const MatchedEquipmentView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MatchedEquipmentController());
    final palette = _Palette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _buildAppBar(context, controller),
      body: Obx(() {
        if (controller.isLoading.value) return _buildLoadingSkeleton();

        return Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Expanded(child: _buildContent(context, controller)),
                  AppGradientButton(
                    margin: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
                    text: controller.buttonText.value,
                    trailingIcon: Icons.arrow_forward_rounded,
                    height: 52.h,
                    onTap: controller.onContinueTapped,
                  ),
                ],
              ),
            ),
            if (controller.showMismatchPrompt.value)
              _buildMismatchPrompt(context, controller),
          ],
        );
      }),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    MatchedEquipmentController controller,
  ) {
    final palette = _Palette.of(context);

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: palette.title, size: 22.r),
        onPressed: controller.onBackTapped,
      ),
      centerTitle: true,
      title: Obx(
        () => Text(
          controller.appBarTitle.value,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w800,
            color: palette.title,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    MatchedEquipmentController controller,
  ) {
    final palette = _Palette.of(context);
    final exercises = controller.exercises;
    final name = controller.selectedEquipmentName.value;
    final count = exercises.length;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(context, controller),
                SizedBox(height: 16.h),
                Center(
                  child: Text(
                    name.isNotEmpty ? name : 'Equipment',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: palette.title,
                      height: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.sectionTitle.value,
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.title,
                        ),
                      ),
                    ),
                    if (count > 0)
                      Text(
                        count == 1 ? '1 exercise' : '$count exercises',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          sliver: exercises.isEmpty
              ? SliverToBoxAdapter(child: _buildEmptyState(context))
              : SliverList.separated(
                  itemCount: count,
                  separatorBuilder: (_, _) => SizedBox(height: 11.h),
                  itemBuilder: (context, index) => Obx(
                    () => _ExerciseCard(
                      exercise: controller.exercises[index],
                      selected: controller.selectedIndex.value == index,
                      onTap: () => controller.onExerciseSelected(index),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildHero(
    BuildContext context,
    MatchedEquipmentController controller,
  ) {
    final palette = _Palette.of(context);
    final url = controller.equipmentImageUrl.value;
    final fallback = Icon(
      Icons.fitness_center_rounded,
      size: 72.r,
      color: AppColors.accent,
    );

    return Container(
      height: 200.h,
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      // White in both themes: the equipment pictures have white backgrounds.
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: _Palette.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: url.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              placeholder: (_, _) => const SizedBox.shrink(),
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final palette = _Palette.of(context);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        'No recommended exercises found for this equipment.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13.sp, color: palette.muted),
      ),
    );
  }

  Widget _buildMismatchPrompt(
    BuildContext context,
    MatchedEquipmentController controller,
  ) {
    final palette = _Palette.of(context);

    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.pureBlack.withValues(alpha: 0.45),
        child: SafeArea(
          child: Center(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20.w),
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sentiment_dissatisfied_outlined,
                        size: 24.r,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'Not the right match?',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: palette.title,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: controller.dismissMismatchPrompt,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.close,
                          size: 22.r,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'No problem. You can select the correct equipment manually or scan again for a better result.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.5,
                      color: palette.muted,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  AppGradientButton(
                    text: 'Select manually',
                    height: 48.h,
                    onTap: controller.onChooseManuallyTapped,
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: OutlinedButton(
                      onPressed: controller.onScanAgainTapped,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: _Palette.primary),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Scan again'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
        children: [
          ShimmerBox(width: double.infinity, height: 200.h, radius: 22),
          SizedBox(height: 16.h),
          Center(
            child: ShimmerBox(width: 160.w, height: 28.h, radius: 8),
          ),
          SizedBox(height: 24.h),
          for (var i = 0; i < 3; i++) ...[
            ShimmerBox(width: double.infinity, height: 100.h, radius: 18),
            SizedBox(height: 11.h),
          ],
        ],
      ),
    );
  }
}

/// One recommended exercise. Uses a still picture: a video player per row
/// would start dozens of decoders at once.
class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.selected,
    required this.onTap,
  });

  final Map<String, dynamic> exercise;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _Palette.of(context);
    final title = exercise['title']?.toString() ?? '';
    final description = exercise['description']?.toString().trim() ?? '';
    final rawImage =
        (exercise['imageUrl'] ?? exercise['image'] ?? exercise['banner'])
            ?.toString()
            .trim() ??
        '';
    final image = rawImage.startsWith('http://')
        ? rawImage.toSecureUrl()
        : rawImage;
    final fallback = Icon(
      Icons.fitness_center_rounded,
      size: 30.r,
      color: AppColors.accent,
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: selected ? _Palette.primary : palette.border,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _Palette.primary.withValues(alpha: selected ? 0.16 : 0.04),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: image.isEmpty
                  ? fallback
                  : CachedNetworkImage(
                      imageUrl: image,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const SizedBox.shrink(),
                      errorWidget: (_, _, _) => fallback,
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: palette.title,
                      height: 1.2,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: palette.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22.r,
              color: selected ? AppColors.accent : palette.border,
            ),
          ],
        ),
      ),
    );
  }
}

/// Colours used on the Workouts tab, so the screens match.
class _Palette {
  const _Palette._(this.isDark);

  factory _Palette.of(BuildContext context) =>
      _Palette._(Theme.of(context).brightness == Brightness.dark);

  final bool isDark;

  // static const Color primary = AppColors.primaryColor;
  static const Color primary = AppColors.primaryColor;

  // Color get background =>
  // isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F9FE);
  Color get background =>
      isDark ? AppColors.darkBg : AppColors.lightSurface;
  // Color get card => isDark ? const Color(0xFF131C2B) : Colors.white;
  Color get card => isDark ? AppColors.darkCard : AppColors.lightBackground;
  // Color get border =>
  // isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
  Color get border =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;
  // Color get title => isDark ? Colors.white : const Color(0xFF0B2253);
  Color get title => isDark ? AppColors.darkText : AppColors.lightText;
  // Color get muted => isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);
  Color get muted => isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
}
