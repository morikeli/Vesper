import 'dart:async';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/widgets.dart';

/// One coordinator per playback screen. The player widget owns disposal.
class VideoPlaybackCoordinator {
  BetterPlayerController? _controller;
  Future<void> _queue = Future<void>.value();
  int _revision = 0;
  bool _closed = false;

  void attach(BetterPlayerController controller) {
    if (_closed) return;
    _controller = controller;
  }

  void detach(BetterPlayerController controller) {
    if (identical(_controller, controller)) _controller = null;
  }

  /// Pause, unmount the old player, then mount the latest requested video.
  /// Intermediate requests are discarded during rapid swipes/taps.
  void switchPlayer({
    required VoidCallback removePlayer,
    required VoidCallback showPlayer,
  }) {
    if (_closed) return;
    final revision = ++_revision;
    _queue = _queue
        .then((_) async {
          if (_closed || revision != _revision) return;
          final controller = _controller;
          if (controller != null) {
            try {
              await controller.pause();
            } catch (error) {
              debugPrint('Could not pause previous player: $error');
            }
          }
          if (_closed || revision != _revision) return;
          removePlayer();
          await WidgetsBinding.instance.endOfFrame;
          if (_closed || revision != _revision) return;
          showPlayer();
        })
        .catchError((Object error, StackTrace stack) {
          debugPrint('Playback switch failed: $error');
        });
  }

  void dispose() {
    _closed = true;
    ++_revision;
    _controller = null;
  }
}

