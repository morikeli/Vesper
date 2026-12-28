import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vesper/shared/widgets/app_button.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../shared/theme/app_colors.dart';

/// Owns exactly one controller. Remove this widget when a short is inactive.
class VesperVideoPlayer extends StatefulWidget {
  const VesperVideoPlayer({
    super.key,
    required this.url,
    this.isShort = false,
    required this.onRetry,
    this.onFirstPlay,
    this.showProgressBar = false,
  });
  final String url;
  final bool isShort;
  final VoidCallback onRetry;
  final VoidCallback? onFirstPlay;
  final bool showProgressBar;

  @override
  State<VesperVideoPlayer> createState() => _VesperVideoPlayerState();
}

class _VesperVideoPlayerState extends State<VesperVideoPlayer>
    with WidgetsBindingObserver {
  late BetterPlayerController _controller;
  bool _failed = false;
  bool _playing = false;
  bool _viewRecorded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _create();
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
          enableFullscreen: true,
          enableMute: true,
          enableProgressText: true,
          enableProgressBar: widget.showProgressBar,
          enableProgressBarDrag: widget.showProgressBar,
          enableSkips: true,
          enablePlaybackSpeed: true,
          enableSubtitles: true,
          progressBarPlayedColor: AppColors.brandCrimson,
          progressBarHandleColor: AppColors.brandCrimson,
          progressBarBufferedColor: Colors.white54,
          progressBarBackgroundColor: Colors.white24,
          controlBarColor: Colors.black54,
          iconsColor: AppColors.brandCrimson,
          playIcon: CupertinoIcons.play_fill,
          pauseIcon: CupertinoIcons.pause_fill,
          muteIcon: CupertinoIcons.volume_off,
          unMuteIcon: CupertinoIcons.volume_up,
          fullscreenEnableIcon: CupertinoIcons.fullscreen,
          fullscreenDisableIcon: CupertinoIcons.fullscreen_exit,
          skipBackIcon: CupertinoIcons.gobackward_10,
          skipForwardIcon: CupertinoIcons.goforward_10,
          loadingColor: AppColors.brandCrimson,
          loadingWidget: const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: AppColors.brandCrimson,
            ),
          ),
        ),
        // React to playback lifecycle events emitted by BetterPlayer.
        eventListener: (event) async {
          // Shorts track play/pause state in the UI so overlays/controls stay in sync;
          // guard with `mounted` to avoid setState after dispose.
          if (widget.isShort &&
              mounted &&
              (event.betterPlayerEventType == BetterPlayerEventType.play ||
                  event.betterPlayerEventType == BetterPlayerEventType.pause)) {
            setState(
              () => _playing =
                  event.betterPlayerEventType == BetterPlayerEventType.play,
            );
          }

          // Mark the player as failed on playback errors if the widget is still active.
          if (event.betterPlayerEventType == BetterPlayerEventType.exception &&
              mounted) {
            setState(() => _failed = true);
          }

          // Record a view once on the very first play event
          if (event.betterPlayerEventType == BetterPlayerEventType.play &&
              !_viewRecorded) {
            _viewRecorded = true;
            widget.onFirstPlay?.call();
          }

          // Keep the screen awake while playback is actively running.
          if (event.betterPlayerEventType == BetterPlayerEventType.play) {
            await WakelockPlus.enable();
          }

          // Release the wake lock when playback pauses or finishes so the screen can dim/lock normally.
          if (event.betterPlayerEventType == BetterPlayerEventType.pause ||
              event.betterPlayerEventType == BetterPlayerEventType.finished) {
            await WakelockPlus.disable();
          }
        },
      ),
      betterPlayerDataSource: BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        widget.url,
        videoFormat: BetterPlayerVideoFormat.hls,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant VesperVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Parent must give a new key when the URL changes.
    assert(oldWidget.url == widget.url && oldWidget.isShort == widget.isShort);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: 'Retry playback',
            isExpanded: false,
            onPressed: widget.onRetry,
          ),
        ),
      );
    }
    if (!widget.isShort) return BetterPlayer(controller: _controller);
    return Stack(
      fit: StackFit.expand,
      children: [
        BetterPlayer(controller: _controller),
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
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => _playing ? _controller.pause() : _controller.play(),
            child: _playing
                ? const SizedBox.expand()
                : const Center(
                    child: Icon(
                      CupertinoIcons.play_circle_fill,
                      color: AppColors.brandCrimson,
                      size: 56,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
