import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/core/utils/helpers/secure_url.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gal/gal.dart';
import 'package:hawiisaac/core/services/app_loading_service.dart';
import 'package:hawiisaac/core/services/storage_service.dart';
import 'package:hawiisaac/features/progress/model/progress_summary_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Colours shared by the page and the exported card. The page is always dark,
/// whatever the app theme, so the hero image can fade into it.
class _P {
  const _P._();

  final Color bg = AppColors.darkBg;
  final Color muted = AppColors.grey;
  final Color text = AppColors.white;
  final Color accent = AppColors.primaryColor;

  /// HYKX blue → cyan, used for the primary action.
  static const brand = [AppColors.primaryColor, AppColors.primaryColor];
  static const success = AppColors.success;

  static _P of(BuildContext c) => const _P._();

  /// Dark gradient surface used by tiles, rows and buttons.
  BoxDecoration surface(double radius) => BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.lightPanel, AppColors.lightPanel, AppColors.darkBg],
      stops: [0, 0.5, 1],
    ),
    borderRadius: BorderRadius.circular(radius),
  );
}

/// Cloudinary links come back as http://; force https so they load on
/// devices that block cleartext traffic.
String _secureUrl(String url) =>
    url.startsWith('http://') ? url.toSecureUrl() : url;

String _formatDuration(int seconds, int minutes) {
  final total = seconds > 0 ? seconds : minutes * 60;
  if (total <= 0) return '0m';
  if (total < 60) return '${total}s';
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  return h > 0 ? '${h}h ${m}m' : '${m}m';
}

String _formatDate(String iso) {
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  final ap = dt.hour >= 12 ? 'PM' : 'AM';
  return '${months[dt.month - 1]} ${dt.day}, ${dt.year} • $h:$mm $ap';
}

/// Detail page for a completed workout: full summary + shareable image card.
class WorkoutSummaryScreen extends StatefulWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.activity,
    this.durationSeconds = 0,
  });

  final DailyActivityItem activity;
  final int durationSeconds;

  @override
  State<WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<WorkoutSummaryScreen> {
  final GlobalKey _cardKey = GlobalKey();
  final GlobalKey _shareBtnKey = GlobalKey();
  bool _busy = false;

  Future<File> _renderCard() async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) throw Exception('Card not ready');
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw Exception('Could not encode image');
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/hykx_workout_${widget.activity.id}_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    return file.writeAsBytes(data.buffer.asUint8List());
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await _renderCard();
      final box = _shareBtnKey.currentContext?.findRenderObject() as RenderBox?;
      final origin = box != null && box.hasSize
          ? box.localToGlobal(Offset.zero) & box.size
          : null;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'Just finished "${widget.activity.title}" on HYKX 💪',
        sharePositionOrigin: origin,
      );
    } catch (e) {
      debugPrint('Share workout failed: $e');
      AppLoadingService.showError('Share Failed', 'Could not generate image.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      var access = await Gal.hasAccess(toAlbum: true);
      if (!access) access = await Gal.requestAccess(toAlbum: true);
      if (!access) {
        AppLoadingService.showError(
          'Permission Needed',
          'Allow photo access in Settings to save images.',
        );
        return;
      }
      final file = await _renderCard();
      await Gal.putImage(file.path, album: 'HYKX');
      AppLoadingService.showSuccess('Saved', 'Workout card saved to Gallery.');
    } catch (e) {
      debugPrint('Save workout failed: $e');
      AppLoadingService.showError('Save Failed', 'Could not save image.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      child: Center(
                        child: RepaintBoundary(
                          key: _cardKey,
                          child: _WorkoutShareCard(
                            activity: widget.activity,
                            durationSeconds: widget.durationSeconds,
                          ),
                        ),
                      ),
                    ),
                    // Floats above the card so it is not part of the export.
                    Positioned(
                      top: MediaQuery.paddingOf(context).top + 8.h,
                      left: 16.w,
                      child: const _BackButton(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _ActionButton(
                        label: 'Save',
                        icon: Icons.download_rounded,
                        onTap: _busy ? null : _save,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      flex: 5,
                      child: _ActionButton(
                        key: _shareBtnKey,
                        label: 'Share',
                        icon: Icons.ios_share_rounded,
                        primary: true,
                        loading: _busy,
                        onTap: _busy ? null : _share,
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
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.overlayInk,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: 'Back',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(Icons.arrow_back_rounded, color: AppColors.white, size: 22.sp),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    final fg = primary ? AppColors.white : p.text;
    final radius = BorderRadius.circular(30.r);
    return DecoratedBox(
      decoration: primary
          ? BoxDecoration(
              gradient: const LinearGradient(colors: _P.brand),
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: _P.brand.first.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            )
          : p.surface(30.r),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 52.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                loading
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      )
                    : Icon(icon, color: fg, size: 21.sp),
                SizedBox(width: 8.w),
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card that is shown on screen AND exported as the shared image.
class _WorkoutShareCard extends StatelessWidget {
  const _WorkoutShareCard({
    required this.activity,
    required this.durationSeconds,
  });

  final DailyActivityItem activity;
  final int durationSeconds;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    final a = activity;
    final volume = a.totalVolumeDisplay.isNotEmpty
        ? a.totalVolumeDisplay
        : '${a.totalVolumeKg.toStringAsFixed(0)} kg';
    final handle = StorageService.username.trim();
    final shown = a.exercises.take(6).toList();
    final extra = a.exercises.length - shown.length;
    final date = _formatDate(a.completedAt);

    // Opaque background so the exported PNG looks like the screen.
    return Container(
      constraints: BoxConstraints(maxWidth: 460.w),
      color: p.bg,
      child: LayoutBuilder(
        builder: (context, box) {
          // Square, so the whole exercise render is visible.
          final heroSize = box.maxWidth;
          return Stack(
            children: [
              _Hero(image: a.image, size: heroSize),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, heroSize - 56.h, 16.w, 12.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Title block ──
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: _P.success,
                          size: 22.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'COMPLETED',
                          style: TextStyle(
                            color: _P.success,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      a.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.text,
                        fontSize: 28.sp,
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    _Meta(
                      icon: Icons.accessibility_new_rounded,
                      text: a.bodyRegionLabel,
                    ),
                    if (date.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      _Meta(icon: Icons.schedule_rounded, text: date),
                    ],

                    // ── Stats ──
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        _Stat(
                          icon: Icons.schedule_rounded,
                          label: 'Duration',
                          value: _formatDuration(
                            durationSeconds,
                            a.durationMinutes,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        _Stat(
                          icon: Icons.fitness_center_rounded,
                          iconTurns: -0.125,
                          label: 'Volume',
                          value: volume,
                        ),
                        SizedBox(width: 10.w),
                        _Stat(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Calories',
                          value: '${a.caloriesBurned}',
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        _Stat(
                          icon: Icons.layers_rounded,
                          label: 'Sets',
                          value: '${a.totalSets}',
                        ),
                        SizedBox(width: 10.w),
                        _Stat(
                          icon: Icons.repeat_rounded,
                          label: 'Reps',
                          value: '${a.totalReps}',
                        ),
                        SizedBox(width: 10.w),
                        _Stat(
                          icon: Icons.fitness_center_rounded,
                          label: 'Exercises',
                          value: '${a.exercises.length}',
                        ),
                      ],
                    ),

                    // ── Exercises ──
                    if (shown.isNotEmpty) ...[
                      SizedBox(height: 18.h),
                      Row(
                        children: [
                          Text(
                            'EXERCISES',
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          const Expanded(
                            child: Divider(color: AppColors.darkSurfaceAlt, height: 1),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      for (final e in shown) _ExerciseRow(exercise: e),
                      if (extra > 0)
                        Text(
                          '+$extra more exercises',
                          style: TextStyle(color: p.muted, fontSize: 12.sp),
                        ),
                    ],

                    // ── Footer / branding ──
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        const Expanded(child: _BrandLine()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: Image.asset(
                            'assets/icons/hykx_logo.png',
                            height: 24.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const Expanded(child: _BrandLine(reversed: true)),
                      ],
                    ),
                    if (handle.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Center(
                        child: Text(
                          handle.startsWith('@') ? handle : '@$handle',
                          style: TextStyle(color: p.muted, fontSize: 11.sp),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Full-width exercise render that fades into the dark page.
class _Hero extends StatelessWidget {
  const _Hero({required this.image, required this.size});

  final String image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    Color fade(double alpha) => p.bg.withValues(alpha: alpha);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          image.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: _secureUrl(image),
                  fit: BoxFit.cover,
                  placeholder: (_, _) => const SizedBox.shrink(),
                  errorWidget: (_, _, _) => const _HeroFallback(),
                )
              : const _HeroFallback(),
          // Top shade keeps the status bar and back button readable; the
          // eased bottom stops avoid a visible edge against the page.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fade(0.75),
                  fade(0.20),
                  fade(0),
                  fade(0),
                  fade(0.25),
                  fade(0.65),
                  fade(0.92),
                  fade(1),
                ],
                stops: const [0, 0.14, 0.28, 0.52, 0.66, 0.78, 0.89, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryColor, AppColors.lightPanel],
        ),
      ),
      child: Icon(
        Icons.fitness_center_rounded,
        color: AppColors.white38,
        size: 72.sp,
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return Row(
      children: [
        Icon(icon, color: p.muted, size: 18.sp),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: p.muted, fontSize: 13.5.sp),
          ),
        ),
      ],
    );
  }
}

class _BrandLine extends StatelessWidget {
  const _BrandLine({this.reversed = false});

  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    final colors = [p.accent.withValues(alpha: 0), p.accent];
    return Container(
      height: 2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          colors: reversed ? colors.reversed.toList() : colors,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    this.iconTurns = 0,
  });

  final IconData icon;
  final String label;
  final String value;
  final double iconTurns;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
        decoration: p.surface(18.r),
        child: Column(
          children: [
            RotationTransition(
              turns: AlwaysStoppedAnimation(iconTurns),
              child: Icon(icon, color: p.accent, size: 24.sp),
            ),
            SizedBox(height: 6.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: p.text,
                  fontSize: 21.sp,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [ui.FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(color: p.muted, fontSize: 11.5.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.exercise});

  final DailyActivityExercise exercise;

  String _detail() {
    final sets = exercise.sets;
    if (sets.isEmpty) return 'Completed';
    final first = sets.first;
    final uniform = sets.every(
      (s) => s.reps == first.reps && s.weightKg == first.weightKg,
    );
    final w = first.weightKg % 1 == 0
        ? first.weightKg.toStringAsFixed(0)
        : first.weightKg.toStringAsFixed(1);
    if (uniform) {
      return first.weightKg > 0
          ? '${sets.length} × ${first.reps} @ $w kg'
          : '${sets.length} × ${first.reps}';
    }
    return '${sets.length} sets';
  }

  static String _kg(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  void _showSets(BuildContext context) {
    final p = _P.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.bg,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                exercise.title,
                style: TextStyle(
                  color: p.text,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 12.h),
              for (final s in exercise.sets)
                Container(
                  margin: EdgeInsets.only(bottom: 8.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: p.surface(14.r),
                  child: Row(
                    children: [
                      Text(
                        'Set ${s.setNumber}',
                        style: TextStyle(color: p.muted, fontSize: 13.sp),
                      ),
                      const Spacer(),
                      Text(
                        s.weightKg > 0
                            ? '${s.reps} reps @ ${_kg(s.weightKg)} kg'
                            : '${s.reps} reps',
                        style: TextStyle(
                          color: p.text,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    final hasSets = exercise.sets.isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: DecoratedBox(
        decoration: p.surface(18.r),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18.r),
            onTap: hasSets ? () => _showSets(context) : null,
            child: Padding(
              padding: EdgeInsets.all(10.w),
              child: Row(
                children: [
                  Container(
                    width: 52.w,
                    height: 52.w,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: exercise.image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: _secureUrl(exercise.image),
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const SizedBox.shrink(),
                            errorWidget: (_, _, _) => _thumbFallback(p),
                          )
                        : _thumbFallback(p),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (exercise.muscles.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            exercise.muscles.take(2).join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.muted, fontSize: 11.5.sp),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    _detail(),
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hasSets)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: p.text,
                      size: 20.sp,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _thumbFallback(_P p) => Container(
    color: AppColors.primarySoft,
    child: Icon(Icons.fitness_center_rounded, color: p.accent, size: 22.sp),
  );
}
