import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/scan/controller/scan_equipment.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class ScanEquipmentView extends StatefulWidget {
  const ScanEquipmentView({super.key});

  @override
  State<ScanEquipmentView> createState() => _ScanEquipmentViewState();
}

class _ScanEquipmentViewState extends State<ScanEquipmentView>
    with SingleTickerProviderStateMixin {
  late final ScanEquipmentController controller;
  late final AnimationController _animController;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ScanEquipmentController());
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.05, end: 0.95).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F9FE);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isDark),
              SizedBox(height: 10.h),
              _buildQuotaBanner(isDark),
              SizedBox(height: 12.h),
              _cameraCard(context),
              SizedBox(height: 16.h),
              _scanButton(),
              SizedBox(height: 10.h),
              Center(
                child: Obx(
                  () => Text(
                    controller.isProcessingScan.value
                        ? 'Analyzing equipment...'
                        : 'Position the equipment inside the frame',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: isDark
                          ? const Color(0xFF9FB0CA)
                          : const Color(0xFF0B2253),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              _buildIdentifiedAndSuggestions(isDark),
              SizedBox(height: 16.h),
              _viewSuggestedWorkoutsButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuotaBanner(bool isDark) {
    return Obx(() {
      if (controller.isProUser.value) {
        return const SizedBox.shrink();
      }
      final remaining = controller.freeScansRemaining.value ?? 0;
      final limit = controller.freeScanLimit.value;
      final isLimitReached = remaining <= 0 || !controller.canScan.value;

      return GestureDetector(
        onTap: isLimitReached
            ? () => Get.toNamed(AppRoute.getPremiumScreen())
            : null,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isLimitReached
                ? const Color(0xFF1074DC).withValues(alpha: 0.14)
                : (isDark ? const Color(0xFF131C2B) : const Color(0xFFE4EFFB)),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark ? const Color(0xFF23324B) : const Color(0xFFD0E2F8),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isLimitReached
                    ? Icons.workspace_premium_rounded
                    : Icons.auto_awesome_rounded,
                size: 16.sp,
                color: const Color(0xFF1074DC),
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  isLimitReached
                      ? '2 free scans used • Upgrade to HYKX Pro'
                      : '$remaining of $limit free AI scans remaining',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0B2253),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHeader(bool isDark) {
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: controller.onBackTapped,
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20.sp,
                color: navyColor,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            Expanded(
              child: Text(
                'Scan Equipment',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: navyColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                if (Get.isRegistered<BottomNavigationController>()) {
                  Get.find<BottomNavigationController>().changeTab(4);
                } else {
                  Get.toNamed(AppRoute.getProfileScreen());
                }
              },
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF1E2D45)
                      : const Color(0xFFE0EEFC),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: const Color(0xFF1074DC),
                  size: 22.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          'Get AI workout suggestions',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5.sp,
            color: mutedColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _cameraCard(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250.h,
      decoration: BoxDecoration(
        color: const Color(0xFF0E1522),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1074DC).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Obx(() {
            if (controller.isCameraInitialized.value &&
                controller.cameraController != null) {
              return FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width:
                      controller.cameraController!.value.previewSize?.height ??
                      1,
                  height:
                      controller.cameraController!.value.previewSize?.width ??
                      1,
                  child: CameraPreview(controller.cameraController!),
                ),
              );
            }
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1074DC)),
            );
          }),
          Center(child: _scanFrame()),
          Obx(() {
            if (!controller.isProcessingScan.value) {
              return const SizedBox.shrink();
            }

            return Container(
              color: Colors.black.withValues(alpha: 0.55),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 14.h),
                  Text(
                    'Scanning equipment...',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _scanFrame() {
    final frameWidth = 280.w;
    final frameHeight = 200.h;
    final bracketSize = 34.w;
    final lineWidth = 220.w;
    const strokeWidth = 3.5;

    return SizedBox(
      width: frameWidth,
      height: frameHeight,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: SizedBox(
              width: bracketSize,
              height: bracketSize,
              child: CustomPaint(
                painter: _CornerBracketPainter(
                  isTop: true,
                  isLeft: true,
                  color: Colors.white,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: bracketSize,
              height: bracketSize,
              child: CustomPaint(
                painter: _CornerBracketPainter(
                  isTop: true,
                  isLeft: false,
                  color: Colors.white,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: SizedBox(
              width: bracketSize,
              height: bracketSize,
              child: CustomPaint(
                painter: _CornerBracketPainter(
                  isTop: false,
                  isLeft: true,
                  color: Colors.white,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: SizedBox(
              width: bracketSize,
              height: bracketSize,
              child: CustomPaint(
                painter: _CornerBracketPainter(
                  isTop: false,
                  isLeft: false,
                  color: Colors.white,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
          ),
          _scanLine(frameHeight, lineWidth, (frameWidth - lineWidth) / 2),
        ],
      ),
    );
  }

  Widget _scanLine(double frameHeight, double lineWidth, double leftOffset) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Positioned(
        top: 10.h + (frameHeight - 20.h) * _animation.value,
        left: leftOffset,
        child: Container(
          width: lineWidth,
          height: 2.0,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.primaryColor.withValues(alpha: 0.85),
                AppColors.primaryColor,
                AppColors.primaryColor.withValues(alpha: 0.85),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scanButton() {
    return Obx(
      () => AppGradientButton(
        text: 'SCAN EQUIPMENT',
        leadingIcon: Icons.camera_alt_rounded,
        iconSize: 22.sp,
        fontSize: 15.sp,
        letterSpacing: 0.4,
        height: 52.h,
        isLoading: controller.isProcessingScan.value,
        onTap: controller.onScanNow,
      ),
    );
  }

  Widget _buildIdentifiedAndSuggestions(bool isDark) {
    final cardColor = isDark ? const Color(0xFF131C2B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF536580);

    return Obx(() {
      final hasIdentified = controller.identifiedEquipmentName.value.isNotEmpty;
      final equipmentTitle = hasIdentified
          ? controller.identifiedEquipmentName.value
          : 'Ready to scan';
      final suggestions = controller.suggestedExerciseNames;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: borderColor),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: const Color(0xFF1074DC).withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasIdentified
                        ? (isDark
                              ? const Color(0xFF10382B)
                              : const Color(0xFFBDF0D8))
                        : (isDark
                              ? const Color(0xFF1E2D45)
                              : const Color(0xFFE0EEFC)),
                  ),
                  child: Icon(
                    hasIdentified
                        ? Icons.check_rounded
                        : Icons.center_focus_strong_rounded,
                    color: hasIdentified
                        ? (isDark
                              ? const Color(0xFF34D399)
                              : const Color(0xFF0D6E48))
                        : const Color(0xFF1074DC),
                    size: 26.sp,
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasIdentified
                            ? 'Equipment identified'
                            : 'AI Equipment Scanner',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        equipmentTitle,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: navyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (suggestions.isNotEmpty) ...[
            SizedBox(height: 18.h),
            Text(
              'Suggested exercises:',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: navyColor,
              ),
            ),
            SizedBox(height: 10.h),
            ...suggestions.map(
              (exerciseName) => Padding(
                padding: EdgeInsets.only(bottom: 7.h),
                child: Row(
                  children: [
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1074DC),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        exerciseName,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: navyColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _viewSuggestedWorkoutsButton(bool isDark) {
    return Obx(() {
      final hasMatched = controller.lastMatchedArguments != null;
      return AppGradientButton(
        text: hasMatched
            ? 'VIEW SUGGESTED WORKOUTS'
            : 'CHOOSE EQUIPMENT MANUALLY',
        trailingIcon: Icons.arrow_forward_rounded,
        height: 52.h,
        letterSpacing: 0.4,
        backgroundColor: hasMatched
            ? null
            : (isDark ? const Color(0xFF1E2D45) : const Color(0xFFE4EFFB)),
        textColor: hasMatched ? Colors.white : const Color(0xFF1074DC),
        showShadow: hasMatched,
        onTap: controller.isProcessingScan.value
            ? null
            : controller.openSuggestedWorkouts,
      );
    });
  }
}

// ─── Corner Bracket Painter (Exact Figma Vectors 2, 3, 4, 5) ────────

class _CornerBracketPainter extends CustomPainter {
  final bool isTop;
  final bool isLeft;
  final Color color;
  final double strokeWidth;

  const _CornerBracketPainter({
    required this.isTop,
    required this.isLeft,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final half = strokeWidth / 2;

    if (isTop && isLeft) {
      // Top-Left (Figma Vector 2: M 1.5, 36.5 V 1.5 H 36.5)
      path.moveTo(half, size.height);
      path.lineTo(half, half);
      path.lineTo(size.width, half);
    } else if (isTop && !isLeft) {
      // Top-Right (Figma Vector 3: Mirrored horizontally)
      path.moveTo(0, half);
      path.lineTo(size.width - half, half);
      path.lineTo(size.width - half, size.height);
    } else if (!isTop && isLeft) {
      // Bottom-Left (Figma Vector 4: Mirrored vertically)
      path.moveTo(half, 0);
      path.lineTo(half, size.height - half);
      path.lineTo(size.width, size.height - half);
    } else {
      // Bottom-Right (Figma Vector 5: Mirrored both)
      path.moveTo(0, size.height - half);
      path.lineTo(size.width - half, size.height - half);
      path.lineTo(size.width - half, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketPainter oldDelegate) =>
      oldDelegate.isTop != isTop ||
      oldDelegate.isLeft != isLeft ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
