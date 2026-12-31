import 'dart:async';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:vesper/shared/widgets/app_button.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../controllers/video_playback_coordinator.dart';

// Expose only the information and action the parent needs.
// Do not expose the Better player controller
class PipControls {
  const PipControls({
    required this.isSupported,
    required this.isActive,
    required this.isEntering,
    required this.onPressed,
  });

  final bool isSupported;
  final bool isActive;
  final bool isEntering;
  final Future<void> Function() onPressed;
}

/// Owns exactly one controller.
/// Remove this widget when a short is inactive.
class VesperVideoPlayer extends StatefulWidget {
  const VesperVideoPlayer({
    super.key,
    required this.url,
    required this.coordinator,
    this.isShort = false,
    required this.onRetry,
    this.onFirstPlay,
    this.showProgressBar = false,
    this.onPipControlsChanged,
  });

  final String url;
  final VideoPlaybackCoordinator coordinator;
  final bool isShort;
  final VoidCallback onRetry;
  final VoidCallback? onFirstPlay;
  final ValueChanged<PipControls?>? onPipControlsChanged;
  final bool showProgressBar;

  @override
  State<VesperVideoPlayer> createState() => _VesperVideoPlayerState();
}

class _VesperVideoPlayerState extends State<VesperVideoPlayer>
    with WidgetsBindingObserver {
  late BetterPlayerController _controller;
  final GlobalKey _playerKey = GlobalKey();
  bool _failed = false;
  bool _playing = false;
  bool _viewRecorded = false;
  bool _controllerCreated = false;

  // Picture-in-Picture state.
  bool _pipSupported = false;
  bool _pipActive = false;
  bool _enteringPip = false;
  Timer? _backgroundPauseTimer;

  Duration _seekOffset = Duration.zero;
  bool _seekForward = false;
  int _seekFlash = 0;

  IconData? _tapIcon;
  int _tapFlash = 0;

  void _notifyPipControlsChanged() {
    widget.onPipControlsChanged?.call(
      PipControls(
        isSupported: _pipSupported,
        isActive: _pipActive,
        isEntering: _enteringPip,
        onPressed: _enterPictureInPicture,
      ),
    );
  }

  // Picture-in-Picture
  Future<void> _checkPipSupport() async {
    try {
      final supported = await _controller.isPictureInPictureSupported();
      if (!mounted) return;
      setState(() => _pipSupported = supported);
      _notifyPipControlsChanged();
    } catch (error, stackTrace) {
      debugPrint('PiP support check failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _enterPictureInPicture() async {
    if (!_pipSupported || _pipActive || _enteringPip) {
      return;
    }

    // Ensure PiP only starts when the video is confirmed to be initialized.
    if (_controller.isVideoInitialized() != true) {
      return;
    }

    setState(() => _enteringPip = true);
    _notifyPipControlsChanged();

    try {
      await _controller.enablePictureInPicture(_playerKey);
    } catch (error) {
      debugPrint('Could not enter PiP: $error');

      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Picture-in-picture is unavailable.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _enteringPip = false);
        _notifyPipControlsChanged();
      }
    }
  }

  Future<void> _seek(bool forward) async {
    // Read the current playback state before calculating a 10-second seek.
    final value = _controller.videoPlayerController?.value;
    final duration = value?.duration;
    final position = value?.position;
    if (duration == null || position == null || duration <= Duration.zero) {
      return;
    }
    // Clamp the target position so seeking cannot go outside the video bounds.
    final delta = Duration(seconds: forward ? 10 : -10);
    final target = Duration(
      milliseconds: (position + delta).inMilliseconds
          .clamp(0, duration.inMilliseconds)
          .toInt(),
    );
    // Track the latest visual flash so a newer action cancels an older reset.
    final flash = ++_seekFlash;
    ++_tapFlash;
    setState(() {
      _tapIcon = null;
      _seekOffset = delta.abs();
      _seekForward = forward;
    });
    await _controller.seekTo(target);
    // Keep the seek indicator visible briefly, unless a newer seek replaces it.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (mounted && flash == _seekFlash) {
      setState(() => _seekOffset = Duration.zero);
    }
  }

  // play and pause
  Future<void> _togglePlayback() async {
    // Capture the previous state and clear competing seek feedback before toggling.
    final wasPlaying = _playing;
    final flash = ++_tapFlash;
    ++_seekFlash;
    setState(() {
      _seekOffset = Duration.zero;
      _tapIcon = wasPlaying
          ? CupertinoIcons.pause_circle_fill
          : CupertinoIcons.play_circle_fill;
    });
    // Pause or play based on the state captured before the icon changed.
    if (wasPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
    // Show the playback feedback briefly, replacing it only if no newer tap occurred.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted && flash == _tapFlash) setState(() => _tapIcon = null);
  }

  // initialize player
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _create() {
    final screenSize = MediaQuery.sizeOf(context);

    final aspectRatio = screenSize.height > 0
        ? screenSize.width / screenSize.height
        : 9 / 16;
    _controller = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true,
        autoDispose: false,
        looping: widget.isShort,
        handleLifecycle: false,
        autoDetectFullscreenAspectRatio: true,
        autoDetectFullscreenDeviceOrientation: true,
        deviceOrientationsOnFullScreen: const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        deviceOrientationsAfterFullScreen: const [DeviceOrientation.portraitUp],
        fit: widget.isShort ? BoxFit.cover : BoxFit.contain,
        aspectRatio: widget.isShort ? aspectRatio : 16 / 9,
        placeholder: Container(
          color: Colors.black,
          alignment: Alignment.center,
          child: const CupertinoActivityIndicator(color: AppColors.brandAmber),
        ),
        controlsConfiguration: BetterPlayerControlsConfiguration(
          showControls: !widget.isShort,
          enablePip: !widget.isShort,
          enableFullscreen: true,
          enableMute: true,
          enableProgressText: true,
          enableProgressBar: widget.showProgressBar,
          enableProgressBarDrag: widget.showProgressBar,
          enableSkips: true,
          enablePlaybackSpeed: true,
          enableSubtitles: true,
          // Progress bar.
          progressBarPlayedColor: AppColors.brandCrimson,
          progressBarHandleColor: AppColors.brandCrimson,
          progressBarBufferedColor: Colors.white54,
          progressBarBackgroundColor: Colors.white24,
          // Video player controls
          controlBarColor: Colors.black54,
          iconsColor: AppColors.brandCrimson,
          playIcon: AppIcons.playVideoIcon,
          pauseIcon: AppIcons.pauseVideoIcon,
          muteIcon: AppIcons.muteVideoIcon,
          unMuteIcon: AppIcons.unMuteVideoIcon,
          fullscreenEnableIcon: AppIcons.fullscreenEnableIcon,
          fullscreenDisableIcon: AppIcons.fullscreenDisableIcon,
          skipBackIcon: AppIcons.rewindVideoIcon,
          skipForwardIcon: AppIcons.fastForwardVideoIcon,
          // loading indicator
          loadingColor: AppColors.brandCrimson,
          loadingWidget: const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: AppColors.brandCrimson,
            ),
          ),
          // Themed modal overflow
          overflowMenuIconsColor: Theme.of(context).colorScheme.onSurface,
          overflowModalColor: Theme.of(context).colorScheme.surface,
          overflowModalTextColor: Theme.of(context).colorScheme.onSurface,
          overflowMenuIcon: AppIcons.overflowMenuIcon,
          pipMenuIcon: AppIcons.pictureInPictureModeIcon,
          playbackSpeedIcon: AppIcons.videoPlaybackSpeedIcon,
          qualitiesIcon: AppIcons.videoQualitiesIcon,
          subtitlesIcon: AppIcons.videoSubtitlesIcon,
          audioTracksIcon: AppIcons.videoAudioTrackIcon,
        ),
        eventListener: _onPlayerEvent,
      ),
      betterPlayerDataSource: BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        widget.url,
        videoFormat: BetterPlayerVideoFormat.hls,
      ),
    );
  }

  // Player events
  Future<void> _onPlayerEvent(BetterPlayerEvent event) async {
    if (!mounted) return;

    final type = event.betterPlayerEventType;

    if (type == BetterPlayerEventType.initialized) {
      unawaited(_checkPipSupport());
    }

    // Track entering PiP.
    if (type == BetterPlayerEventType.pipStart) {
      _backgroundPauseTimer?.cancel();
      _backgroundPauseTimer = null;
      setState(() {
        _pipActive = true;
        _enteringPip = false;
      });
      _notifyPipControlsChanged();
    }

    // Track leaving PiP.
    if (type == BetterPlayerEventType.pipStop) {
      setState(() {
        _pipActive = false;
        _enteringPip = false;
      });
      _notifyPipControlsChanged();
    }

    // Keep Shorts playback state synchronized.
    if (widget.isShort &&
        (type == BetterPlayerEventType.play ||
            type == BetterPlayerEventType.pause)) {
      setState(() {
        _playing = type == BetterPlayerEventType.play;
      });
    }

    // Handle playback errors.
    if (type == BetterPlayerEventType.exception) {
      setState(() => _failed = true);
    }

    // Record a view only on the first play.
    if (type == BetterPlayerEventType.play && !_viewRecorded) {
      _viewRecorded = true;
      widget.onFirstPlay?.call();
    }

    // Keep the screen awake during playback.
    if (type == BetterPlayerEventType.play) {
      await WakelockPlus.enable();
    }

    // Release the wake lock when playback stops.
    if (type == BetterPlayerEventType.pause ||
        type == BetterPlayerEventType.finished) {
      await WakelockPlus.disable();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_controllerCreated) {
      _controllerCreated = true;
      _create();
    }
  }

  @override
  void didUpdateWidget(covariant VesperVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Parent must give a new key when the URL changes.
    assert(oldWidget.url == widget.url && oldWidget.isShort == widget.isShort);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _backgroundPauseTimer?.cancel();
      _backgroundPauseTimer = null;
      return;
    }
    if (!_controllerCreated) return;
    // Do not pause while using PiP.
    if (_pipActive) return;
    // Inactive can occur during native PiP transitions.
    // Only pause when the app actually backgrounds.
    if (state == AppLifecycleState.paused &&
        defaultTargetPlatform == TargetPlatform.iOS) {
      // AVKit reports PiP asynchronously; Better Player pauses natively if PiP
      // does not take over, so don't interrupt that transition here.
      return;
    }
    if (state == AppLifecycleState.paused &&
        defaultTargetPlatform == TargetPlatform.android) {
      // Give Android's native PiP status event time to arrive before pausing.
      _backgroundPauseTimer?.cancel();
      _backgroundPauseTimer = Timer(const Duration(milliseconds: 500), () {
        _backgroundPauseTimer = null;
        if (!mounted || _pipActive || _enteringPip) return;
        unawaited(_controller.pause());
      });
      return;
    }
    if (_enteringPip) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_controller.pause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backgroundPauseTimer?.cancel();
    widget.coordinator.detach(_controller);
    unawaited(WakelockPlus.disable());
    _controller.dispose(forceDispose: true);
    super.dispose();
  }

  // Player UI
  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppButton(
            label: 'Retry playback',
            isExpanded: false,
            onPressed: widget.onRetry,
          ),
        ),
      );
    }

    // Long-form videos use Better Player's native controls.
    if (!widget.isShort) {
      return BetterPlayer(key: _playerKey, controller: _controller);
    }

    // Shorts use custom playback controls.
    return Stack(
      fit: StackFit.expand,
      children: [
        BetterPlayer(key: _playerKey, controller: _controller),
        // Gradient overlay.
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Colors.transparent,
                    Color(0x99000000),
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
        ),

        // Tap and double-tap gesture zones.
        Positioned.fill(
          child: Row(
            children: [
              Expanded(child: _gestureZone(false)),
              Expanded(child: _gestureZone(true)),
            ],
          ),
        ),

        // Play/pause feedback.
        if (_tapIcon != null && _seekOffset == Duration.zero)
          IgnorePointer(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.darkSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(_tapIcon, color: AppColors.brandCrimson, size: 60),
              ),
            ),
          ),

        // Double-tap seek feedback.
        if (_seekOffset != Duration.zero)
          IgnorePointer(
            child: Align(
              alignment: _seekForward
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      _seekForward ? '+10s »' : '« -10s',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Shorts progress bar.
        if (widget.showProgressBar)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              child: _ShortProgress(controller: _controller),
            ),
          ),
      ],
    );
  }

  Widget _gestureZone(bool forward) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _togglePlayback,
    onDoubleTap: () => _seek(forward),
    child: const SizedBox.expand(),
  );
}

/// Reads the existing player's position; never creates another controller.
class _ShortProgress extends StatefulWidget {
  const _ShortProgress({required this.controller});

  final BetterPlayerController controller;

  @override
  State<_ShortProgress> createState() => _ShortProgressState();
}

class _ShortProgressState extends State<_ShortProgress> {
  late final Ticker _ticker;
  double _fraction = 0;
  double? _dragFraction;
  bool _seeking = false;
  bool _hasDuration = false;

  @override
  void initState() {
    super.initState();
    _ticker = Ticker((_) => _update())..start();
  }

  void _update() {
    if (_dragFraction != null || _seeking) return;
    final value = widget.controller.videoPlayerController?.value;
    final duration = value?.duration?.inMilliseconds ?? 0;
    final position = value?.position.inMilliseconds ?? 0;
    final next = duration > 0
        ? (position / duration).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final hasDuration = duration > 0;
    if (hasDuration != _hasDuration ||
        (next - _fraction).abs() >= 0.001 ||
        (next == 0 && _fraction != 0)) {
      setState(() {
        _fraction = next;
        _hasDuration = hasDuration;
      });
    }
  }

  Future<void> _finishSeek(double fraction) async {
    final duration = widget.controller.videoPlayerController?.value.duration;
    if (duration == null || duration <= Duration.zero) {
      setState(() => _dragFraction = null);
      return;
    }
    setState(() {
      _fraction = fraction;
      _dragFraction = null;
      _seeking = true;
    });
    try {
      await widget.controller.seekTo(
        Duration(milliseconds: (duration.inMilliseconds * fraction).round()),
      );
    } finally {
      if (mounted) {
        setState(() => _seeking = false);
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.controller.videoPlayerController?.value.duration;

    final enabled = duration != null && duration > Duration.zero && !_seeking;

    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        padding: EdgeInsets.zero,

        // Played portion
        activeTrackColor: AppColors.brandCrimson,

        // Unplayed portion
        inactiveTrackColor: const Color(0xFFBDBDBD),

        // Seek handle
        thumbColor: AppColors.brandCrimson,

        // Touch feedback
        overlayColor: AppColors.brandCrimson.withValues(alpha: 0.20),

        // Maintain visibility when seeking is disabled
        disabledActiveTrackColor: AppColors.brandCrimson,
        disabledInactiveTrackColor: const Color(0xFFBDBDBD),
        disabledThumbColor: AppColors.brandCrimson,

        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 6,
          disabledThumbRadius: 6,
        ),

        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),

        trackShape: const RoundedRectSliderTrackShape(),
        trackGap: 0,
      ),
      child: Slider(
        value: _dragFraction ?? _fraction,

        onChangeStart: enabled
            ? (value) {
                setState(() => _dragFraction = value);
              }
            : null,

        onChanged: enabled
            ? (value) {
                setState(() => _dragFraction = value);
              }
            : null,

        onChangeEnd: enabled ? _finishSeek : null,
      ),
    );
  }
}
