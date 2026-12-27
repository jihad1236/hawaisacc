import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gal/gal.dart';
import 'package:hawiisaac/core/services/app_loading_service.dart';
import 'package:hawiisaac/core/services/storage_service.dart';
import 'package:hawiisaac/features/progress/model/progress_summary_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Theme-aware colour set shared by the page and the exported card.
class _P {
  const _P._({
    required this.dark,
    required this.bg,
    required this.bgGradient,
    required this.card,
    required this.cardGradient,
    required this.tile,
    required this.border,
    required this.muted,
    required this.text,
    required this.accent,
    required this.accentText,
    required this.brand,
  });

  final bool dark;
  final Color bg;
  final List<Color> bgGradient;
  final Color card;
  final List<Color> cardGradient;
  final List<Color> tile;
  final Color border;
  final Color muted;
  final Color text;
  final Color accent;
  final Color accentText;
  final List<Color> brand;

  static const _brand = [Color(0xFF1074DC), Color(0xFF00C6FF)];

  static const _dark = _P._(
    dark: true,
    bg: Color(0xFF0A0F1A),
    bgGradient: [Color(0xFF0A0F1A), Color(0xFF0D1B33)],
    card: Color(0xFF131C2B),
    cardGradient: [Color(0xFF14233D), Color(0xFF0B1220)],
    tile: [Color(0xFF1A2A46), Color(0xFF111B2E)],
    border: Color(0xFF23324B),
    muted: Color(0xFF9FB0CA),
    text: Colors.white,
    accent: Color(0xFF1074DC),
    accentText: Color(0xFF00E5FF),
    brand: _brand,
  );

  static const _light = _P._(
    dark: false,
    bg: Color(0xFFF6F9FE),
    bgGradient: [Color(0xFFF6F9FE), Color(0xFFE3EEFC)],
    card: Colors.white,
    cardGradient: [Colors.white, Color(0xFFE9F2FE)],
    tile: [Colors.white, Color(0xFFEAF3FF)],
    border: Color(0xFFD3E3F8),
    muted: Color(0xFF475B7D),
    text: Color(0xFF0B2253),
    accent: Color(0xFF1074DC),
    accentText: Color(0xFF1074DC),
    brand: _brand,
  );

  static _P of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? _dark : _light;
}

/// Cloudinary links come back as http://; force https so they load on
/// devices that block cleartext traffic.
String _secureUrl(String url) =>
    url.startsWith('http://') ? url.replaceFirst('http://', 'https://') : url;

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
  return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $h:$mm $ap';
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
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: p.text),
        title: Text(
          'Workout Summary',
          style: TextStyle(
            color: p.text,
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: p.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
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
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _save,
                        icon: const Icon(Icons.download_rounded, size: 20),
                        label: const Text('Save'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.text,
                          side: BorderSide(color: p.border, width: 1.4),
                          minimumSize: Size.fromHeight(50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          textStyle: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: p.brand),
                          borderRadius: BorderRadius.circular(14.r),
                          boxShadow: [
                            BoxShadow(
                              color: p.accent.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          key: _shareBtnKey,
                          onPressed: _busy ? null : _share,
                          icon: _busy
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.ios_share_rounded, size: 20),
                          label: const Text('Share'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: Size.fromHeight(50.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            textStyle: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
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
    final muscles = a.muscleGroups.take(6).toList();
    final shown = a.exercises.take(6).toList();
    final extra = a.exercises.length - shown.length;

    return Container(
      constraints: BoxConstraints(maxWidth: 460.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: p.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.cardGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: (p.dark ? Colors.black : p.accent).withValues(
              alpha: p.dark ? 0.45 : 0.18,
            ),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero ──
          SizedBox(
            height: 210.h,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                a.image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: _secureUrl(a.image),
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(color: p.card),
                        errorWidget: (_, _, _) => const _HeroFallback(),
                      )
                    : const _HeroFallback(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        p.dark
                            ? p.cardGradient.first
                            : const Color(0xFF0B1B36).withValues(alpha: 0.92),
                      ],
                      stops: const [0.2, 1],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        p.brand.first.withValues(alpha: 0.28),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 14.h,
                  left: 14.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: const Color(0xFF00E676),
                          size: 14.sp,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          'COMPLETED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16.w,
                  right: 16.w,
                  bottom: 10.h,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${a.bodyRegionLabel}  •  ${_formatDate(a.completedAt)}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Stats ──
                Row(
                  children: [
                    _Stat(
                      icon: Icons.timer_outlined,
                      label: 'Duration',
                      value: _formatDuration(
                        durationSeconds,
                        a.durationMinutes,
                      ),
                    ),
                    _Stat(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Volume',
                      value: volume,
                    ),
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
                    _Stat(
                      icon: Icons.repeat_rounded,
                      label: 'Reps',
                      value: '${a.totalReps}',
                    ),
                    _Stat(
                      icon: Icons.fitness_center_rounded,
                      label: 'Exercises',
                      value: '${a.exercises.length}',
                    ),
                  ],
                ),

                // ── Muscles ──
                if (muscles.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  Wrap(
                    spacing: 6.w,
                    runSpacing: 6.h,
                    children: [
                      for (final m in muscles)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: p.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: p.accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            m,
                            style: TextStyle(
                              color: p.accentText,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                // ── Exercises ──
                if (shown.isNotEmpty) ...[
                  SizedBox(height: 18.h),
                  Text(
                    'EXERCISES',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  for (final e in shown) _ExerciseRow(exercise: e),
                  if (extra > 0)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '+$extra more exercises',
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 12.sp,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],

                // ── Footer / branding ──
                SizedBox(height: 18.h),
                Divider(color: p.border, height: 1),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (r) =>
                          LinearGradient(colors: p.brand).createShader(r),
                      child: Text(
                        'HYKX',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (handle.isNotEmpty)
                      Text(
                        handle.startsWith('@') ? handle : '@$handle',
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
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
          colors: [Color(0xFF1074DC), Color(0xFF0B2253)],
        ),
      ),
      child: Icon(
        Icons.fitness_center_rounded,
        color: Colors.white24,
        size: 72.sp,
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 3.w),
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.tile,
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: p.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: p.accentText, size: 18.sp),
            SizedBox(height: 5.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: p.text,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(color: p.muted, fontSize: 10.5.sp),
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

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(
              width: 40.w,
              height: 40.w,
              child: exercise.image.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: _secureUrl(exercise.image),
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(color: p.card),
                      errorWidget: (_, _, _) => _thumbFallback(p),
                    )
                  : _thumbFallback(p),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.text,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (exercise.muscles.isNotEmpty)
                  Text(
                    exercise.muscles.take(2).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.muted, fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            _detail(),
            style: TextStyle(
              color: p.accentText,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbFallback(_P p) => Container(
    color: p.accent.withValues(alpha: 0.18),
    child: Icon(Icons.fitness_center_rounded, color: p.accentText, size: 18.sp),
  );
}
