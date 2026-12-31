import 'package:hawiisaac/core/utils/helpers/secure_url.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/features/scan/controller/equipment_controller.dart';

class EquipmentView extends StatelessWidget {
  const EquipmentView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EquipmentController());

    final palette = _Palette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _buildAppBar(context, controller),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingSkeleton(context);
        }

        if (controller.allEquipments.isEmpty &&
            controller.errorMessage.isNotEmpty) {
          return _buildErrorState(context, controller);
        }

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: Column(
                children: [
                  Text(
                    'Pick a machine or tool to see its exercises.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: palette.muted,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  _buildSearchBar(context, controller),
                ],
              ),
            ),
            _buildCategoryChips(context, controller),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.accent,
                onRefresh: controller.fetchEquipments,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
                  child: _buildEquipmentGrid(context, controller),
                ),
              ),
            ),
            _buildContinueButton(context, controller),
          ],
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: AppBar
  // ─────────────────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    EquipmentController controller,
  ) {
    final titleColor = _Palette.of(context).title;

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: titleColor, size: 22.r),
        onPressed: controller.onBackTapped,
      ),
      centerTitle: true,
      title: Obx(
        () => Text(
          controller.appBarTitle.value,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: Search Bar
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildSearchBar(BuildContext context, EquipmentController controller) {
    final palette = _Palette.of(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(28.r),
      borderSide: BorderSide(color: color),
    );

    return Obx(
      () => TextField(
        controller: controller.searchController,
        textInputAction: TextInputAction.search,
        style: TextStyle(fontSize: 14.5.sp, color: palette.title),
        decoration: InputDecoration(
          hintText: controller.searchHint.value,
          hintStyle: TextStyle(fontSize: 14.5.sp, color: palette.muted),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22.r,
            color: AppColors.accent,
          ),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20.r,
                    color: palette.muted,
                  ),
                  onPressed: controller.searchController.clear,
                )
              : null,
          contentPadding: EdgeInsets.symmetric(vertical: 13.h),
          filled: true,
          fillColor: palette.card,
          enabledBorder: border(palette.border),
          focusedBorder: border(_Palette.primary),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: Category Chips
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCategoryChips(
    BuildContext context,
    EquipmentController controller,
  ) {
    final palette = _Palette.of(context);

    return SizedBox(
      height: 38.h,
      child: Obx(() {
        final labels = controller.categories.toList();
        final selectedIndex = controller.selectedCategoryIndex.value;

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          itemCount: labels.length,
          separatorBuilder: (_, _) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final selected = selectedIndex == index;
            return ChoiceChip(
              label: Text(labels[index]),
              labelStyle: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? AppColors.onPrimary : palette.title,
              ),
              selected: selected,
              selectedColor: _Palette.primary,
              backgroundColor: palette.chip,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              showCheckmark: false,
              onSelected: (_) => controller.onCategorySelected(index),
            );
          },
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: Equipment Grid
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildEquipmentGrid(
    BuildContext context,
    EquipmentController controller,
  ) {
    return Obx(() {
      final items = controller.filteredEquipments;

      if (items.isEmpty) {
        return _buildEmptyState(context, controller);
      }

      return GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.8,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _buildEquipmentCard(context, controller, index);
        },
      );
    });
  }

  Widget _buildEmptyState(
    BuildContext context,
    EquipmentController controller,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSearchActive = controller.searchQuery.value.trim().isNotEmpty;
    final isCategoryFiltered = controller.selectedCategoryIndex.value > 0;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60.r,
              height: 60.r,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearchActive
                    ? Icons.search_off_rounded
                    : Icons.fitness_center_rounded,
                size: 30.r,
                color: AppColors.lightTextSubtle,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              isSearchActive ? 'No matching equipment' : 'No equipment found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.blackColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              isSearchActive
                  ? 'No equipment matches "${controller.searchQuery.value.trim()}". Try another name or keyword.'
                  : 'There is no equipment available in this category.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.lightTextSubtle,
                height: 1.4,
              ),
            ),
            if (isSearchActive || isCategoryFiltered) ...[
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: () {
                  controller.searchController.clear();
                  controller.selectedCategoryIndex.value = 0;
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: _Palette.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Reset filters',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    EquipmentController controller,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 32.r,
                color: AppColors.lightTextSubtle,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load equipment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.blackColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : 'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.lightTextSubtle,
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            GestureDetector(
              onTap: controller.fetchEquipments,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: _Palette.primary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 18.r,
                      color: AppColors.onPrimary,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Try Again',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // HELPER: Equipment Card
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildEquipmentCard(
    BuildContext context,
    EquipmentController controller,
    int index,
  ) {
    return Obx(() {
      final items = controller.filteredEquipments;
      if (index >= items.length) return const SizedBox.shrink();

      final equipment = items[index];
      final selected = controller.selectedEquipmentIndex.value == index;
      final image = equipment['image']?.toString() ?? '';
      final title = equipment['title']?.toString() ?? '';
      final name = title.isNotEmpty
          ? title
          : equipment['name']?.toString() ?? '';
      final count =
          equipment['linkedExercises'] ??
          (equipment['recommendedExercises'] as List?)?.length ??
          0;
      final palette = _Palette.of(context);

      final fallback = Icon(
        Icons.fitness_center_rounded,
        size: 40.r,
        color: AppColors.accent,
      );

      return GestureDetector(
        onTap: () => controller.onEquipmentSelected(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: selected ? _Palette.primary : palette.border,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _Palette.primary.withValues(
                  alpha: selected ? 0.18 : 0.05,
                ),
                blurRadius: selected ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(13.r),
                      ),
                      child: image.isEmpty
                          ? fallback
                          : CachedNetworkImage(
                              imageUrl: image.startsWith('http://')
                                  ? image.toSecureUrl()
                                  : image,
                              fit: BoxFit.contain,
                              placeholder: (_, _) => const SizedBox.shrink(),
                              errorWidget: (_, _, _) => fallback,
                            ),
                    ),
                    if (selected)
                      Positioned(
                        top: 6.r,
                        right: 6.r,
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 22.r,
                          color: AppColors.accent,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 9.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w800,
                    color: palette.title,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.h),
                child: Text(
                  count == 1 ? '1 exercise' : '$count exercises',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: Continue Button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildContinueButton(
    BuildContext context,
    EquipmentController controller,
  ) {
    return SafeArea(
      top: false,
      child: Obx(
        () => AppGradientButton(
          margin: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
          text: controller.buttonText.value,
          trailingIcon: Icons.arrow_forward_rounded,
          height: 52.h,
          isLoading: controller.isDetailLoading.value,
          onTap: controller.onContinueTapped,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // SECTION: Loading Skeleton
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildLoadingSkeleton(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: double.infinity, height: 50.h, radius: 8),
          SizedBox(height: 16.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(
                4,
                (index) => Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: ShimmerBox(width: 80.w, height: 36.h, radius: 8),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.8,
            ),
            itemCount: 6,
            itemBuilder: (context, index) =>
                ShimmerBox(width: double.infinity, height: 155.h, radius: 8),
          ),
        ],
      ),
    );
  }
}

/// Colours used on the Workouts tab, so both screens match.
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
  // Color get chip => isDark ? const Color(0xFF131C2B) : const Color(0xFFE4EFFB);
  Color get chip => isDark ? AppColors.darkCard : AppColors.primarySoft;
  // Color get border =>
  // isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
  Color get border =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;
  // Color get title => isDark ? Colors.white : const Color(0xFF0B2253);
  Color get title => isDark ? AppColors.darkText : AppColors.lightText;
  // Color get muted => isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);
  Color get muted => isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
}
