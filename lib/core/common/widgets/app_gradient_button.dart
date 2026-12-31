import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A global customizable gradient/pill primary button with optional leading/trailing
/// icons, loading state, and ripple feedback.
class AppGradientButton extends StatelessWidget {
  const AppGradientButton({
    super.key,
    required this.text,
    required this.onTap,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.height,
    this.width = double.infinity,
    this.borderRadius = 28,
    this.gradientColors,
    this.backgroundColor,
    // this.textColor = Colors.white,
    this.textColor = AppColors.onPrimary,
    this.fontSize,
    this.fontWeight = FontWeight.w700,
    this.letterSpacing = 0.2,
    this.iconSize,
    this.margin,
    this.showShadow = true,
  });

  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double? height;
  final double? width;
  final double borderRadius;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final Color textColor;
  final double? fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;
  final double? iconSize;
  final EdgeInsetsGeometry? margin;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final isDisabled = isLoading || onTap == null;
    final colors =
        gradientColors ??
        const <Color>[AppColors.primaryLight, AppColors.primaryColor];
    final effectiveHeight = height ?? 50.h;
    final radius = BorderRadius.circular(borderRadius.r);
    final effectiveIconSize = iconSize ?? 18.sp;

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Opacity(
        opacity: isDisabled ? 0.65 : 1.0,
        child: Container(
          width: width,
          height: effectiveHeight,
          decoration: BoxDecoration(
            color: backgroundColor,
            gradient: backgroundColor == null
                ? LinearGradient(colors: colors)
                : null,
            borderRadius: radius,
            boxShadow: showShadow && backgroundColor == null && !isDisabled
                ? [
                    BoxShadow(
                      color: colors.last.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              onTap: isDisabled ? null : onTap,
              borderRadius: radius,
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: CircularProgressIndicator(
                          color: textColor,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leadingIcon != null) ...[
                            Icon(
                              leadingIcon,
                              size: effectiveIconSize,
                              color: textColor,
                            ),
                            SizedBox(width: 8.w),
                          ],
                          Flexible(
                            child: Text(
                              text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: fontSize ?? 14.5.sp,
                                fontWeight: fontWeight,
                                color: textColor,
                                letterSpacing: letterSpacing,
                              ),
                            ),
                          ),
                          if (trailingIcon != null) ...[
                            SizedBox(width: 8.w),
                            Icon(
                              trailingIcon,
                              size: effectiveIconSize,
                              color: textColor,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
