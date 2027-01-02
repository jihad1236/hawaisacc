import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/foundation.dart';
import 'package:hawiisaac/core/utils/helpers/secure_url.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/core/utils/helpers/video_url_helper.dart';
import 'package:hawiisaac/core/utils/logging/logger.dart';
import 'package:video_player/video_player.dart';

import 'exercise_detail_colors.dart';

/// Exercise media (mp4 / animated GIF / still image) shown uncropped.
///
/// The media keeps its real aspect ratio (`BoxFit.contain`) and sits directly
/// on the screen background, so nothing is cut off and there is no visible
/// frame. Tap a video to pause / resume it.
class ExerciseHeroMedia extends StatefulWidget {
  const ExerciseHeroMedia({
    super.key,
    required this.imageUrl,
    required this.videoUrl,
    this.attribution = '',
    this.maxHeightFactor = 0.42,
  });

  final String imageUrl;
  final String videoUrl;
  final String attribution;

  /// Maximum media height as a fraction of the screen height.
  final double maxHeightFactor;

  @override
  State<ExerciseHeroMedia> createState() => _ExerciseHeroMediaState();
}

class _ExerciseHeroMediaState extends State<ExerciseHeroMedia> {
  VideoPlayerController? _controller;
  bool _hasVideoError = false;
  int _loadToken = 0;

  bool get _isGif => VideoUrlHelper.isGif(widget.videoUrl);
  bool get _hasVideo =>
      widget.videoUrl.trim().isNotEmpty && !_hasVideoError && !_isGif;
  bool get _ready => _controller?.value.isInitialized ?? false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(covariant ExerciseHeroMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposeController();
      _hasVideoError = false;
      _initializeVideo();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    final rawUrl = widget.videoUrl.trim();
    if (rawUrl.isEmpty || _isGif) return;
    final url = rawUrl.startsWith('http://') ? rawUrl.toSecureUrl() : rawUrl;
    final token = ++_loadToken;

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(url),
        // Android's texture renderer ignores the decoder's crop and shows a
        // garbled strip beside the video; a native view draws it correctly.
        viewType: defaultTargetPlatform == TargetPlatform.android
            ? VideoViewType.platformView
            : VideoViewType.textureView,
      );
      _controller = controller;
      await controller.initialize();
      if (!mounted || token != _loadToken) {
        controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(1.0);
      await controller.play();
      controller.addListener(_onVideoTick);
      if (mounted) setState(() {});
    } catch (error) {
      AppLoggerHelper.warning('Exercise video failed to load: $error');
      if (mounted && token == _loadToken) {
        setState(() {
          _controller = null;
          _hasVideoError = true;
        });
      }
    }
  }

  void _onVideoTick() {
    if (mounted) setState(() {});
  }

  void _disposeController() {
    _loadToken++;
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onVideoTick);
    controller?.dispose();
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !_ready) return;
    controller.value.isPlaying ? controller.pause() : controller.play();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight =
        MediaQuery.sizeOf(context).height * widget.maxHeightFactor;

    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Center(child: _media(maxHeight)),
        ),
        if (widget.attribution.isNotEmpty) ...[
          SizedBox(height: 6.h),
          Text(
            widget.attribution,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              color: ExerciseDetailColors.of(context).muted,
            ),
          ),
        ],
      ],
    );
  }

  Widget _media(double maxHeight) {
    if (_hasVideo) return _video();
    if (_isGif) return _image(widget.videoUrl, maxHeight, aspectRatio: 4 / 3);
    return _image(widget.imageUrl, maxHeight);
  }

  Widget _video() {
    final controller = _controller;
    if (controller == null || !_ready) {
      // Loading: only the shared shimmer (no thumbnail, no spinner).
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: ShimmerBox(
          width: double.infinity,
          height: double.infinity,
          radius: 18,
        ),
      );
    }

    final aspect = controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 16 / 9;
    final playing = controller.value.isPlaying;

    return GestureDetector(
      onTap: _togglePlayback,
      child: AspectRatio(
        aspectRatio: aspect,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            // Rounded corners are painted on top: Android's native video view
            // cannot be clipped reliably.
            Positioned.fill(
              child: CustomPaint(
                painter: _CornerMaskPainter(
                  color: ExerciseDetailColors.of(context).background,
                  radius: 18.r,
                ),
              ),
            ),
            AnimatedOpacity(
              opacity: playing ? 0 : 1,
              duration: const Duration(milliseconds: 180),
              child: Container(
                width: 54.r,
                height: 54.r,
                decoration: BoxDecoration(
                  color: AppColors.pureBlack.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.white,
                  size: 34.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image(
    String rawUrl,
    double maxHeight, {
    double aspectRatio = 16 / 9,
  }) {
    final url = rawUrl.trim();
    if (url.isEmpty) return _placeholder();
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: url.startsWith('http')
          ? _networkImage(url)
          : Image.asset(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _placeholder(),
            ),
    );
  }

  Widget _networkImage(String rawUrl) {
    final url = rawUrl.trim().startsWith('http://')
        ? rawUrl.trim().toSecureUrl()
        : rawUrl.trim();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      width: double.infinity,
      placeholder: (_, _) => const ShimmerBox(
        width: double.infinity,
        height: double.infinity,
        radius: 0,
      ),
      errorWidget: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Center(
        child: Icon(
          Icons.fitness_center_rounded,
          size: 56.r,
          color: ExerciseDetailColors.primary.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

/// Covers the four corners with the page colour.
class _CornerMaskPainter extends CustomPainter {
  const _CornerMaskPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    // Slightly larger than the video, so no edge line shows at the corners.
    final outer = (Offset.zero & size).inflate(0.5);
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CornerMaskPainter old) =>
      old.color != color || old.radius != radius;
}
