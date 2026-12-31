import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

abstract final class AppIcons {
  AppIcons._();

  // Brand logos
  static const IconData appleLogo = Icons.apple;

  // custom SVG
  static const String googleLogo = 'assets/icons/google-logo.svg';

  /// [brandLogo] widget renders a monochrome SVG tinted to [color], or falls back to the
  /// surrounding [IconTheme] color (matching Cupertino/Material icons).
  static Widget brandLogo(
    String assetPath, {
    double size = 20,
    Color? color,
    BoxFit fit = BoxFit.contain,
    String? semanticsLabel,
  }) {
    return Builder(
      builder: (context) {
        final effectiveColor = color ?? IconTheme.of(context).color;
        return SvgPicture.asset(
          assetPath,
          colorFilter: effectiveColor != null
              ? ColorFilter.mode(effectiveColor, BlendMode.srcIn)
              : null,
          width: size,
          height: size,
          fit: fit,
          semanticsLabel: semanticsLabel,
        );
      },
    );
  }

  // Navigation
  // App bar
  static const IconData previousScreenIcon = CupertinoIcons.chevron_back;
  static const IconData notificationsIcon = CupertinoIcons.bell;
  static const IconData notificationsIconFill = CupertinoIcons.bell_fill;
  static const IconData searchIcon = CupertinoIcons.search;

  // Bottom navbar
  static const IconData homeIcon = CupertinoIcons.house;
  static const IconData homeIconFill = CupertinoIcons.house_fill;
  static const IconData shortsIcon = CupertinoIcons.play_circle;
  static const IconData shortsIconFill = CupertinoIcons.play_circle_fill;
  static const IconData uploadIcon = CupertinoIcons.cloud_upload;
  static const IconData uploadIconFill = CupertinoIcons.cloud_upload_fill;
  static const IconData userProfileIcon = CupertinoIcons.person_crop_circle;
  static const IconData userProfileIconFill =
      CupertinoIcons.person_crop_circle_fill;

  // Form icons
  static const IconData fullNameIcon = CupertinoIcons.person;
  static const IconData fullNameIconFill = CupertinoIcons.person_alt;
  static const IconData emailIcon = CupertinoIcons.mail;
  static const IconData emailIconFill = CupertinoIcons.mail_solid;
  static const IconData usernameIcon = CupertinoIcons.at_circle;
  static const IconData usernameIconFill = CupertinoIcons.at_circle_fill;
  static const IconData genderIcon = CupertinoIcons.person_2;
  static const IconData genderIconFill = CupertinoIcons.person_2_alt;
  static const IconData togglePasswordOnIcon = CupertinoIcons.eye;
  static const IconData togglePasswordOnIconFill = CupertinoIcons.eye_fill;
  static const IconData togglePasswordOffIcon = CupertinoIcons.eye_slash;
  static const IconData togglePasswordOffIconFill =
      CupertinoIcons.eye_slash_fill;
  static const IconData passwordIcon = CupertinoIcons.lock;
  static const IconData passwordIconFill = CupertinoIcons.lock_fill;
  static const IconData confirmPasswordIcon = CupertinoIcons.lock_shield;
  static const IconData confirmPasswordIconFill =
      CupertinoIcons.lock_shield_fill;

  // Playback controls
  static const IconData playVideoIcon = CupertinoIcons.play_circle_fill;
  static const IconData pauseVideoIcon = CupertinoIcons.pause_circle_fill;
  static const IconData muteVideoIcon = CupertinoIcons.volume_off;
  static const IconData unMuteVideoIcon = CupertinoIcons.volume_up;
  static const IconData rewindVideoIcon = CupertinoIcons.gobackward_10;
  static const IconData fastForwardVideoIcon = CupertinoIcons.goforward_10;
  static const IconData fullscreenEnableIcon = CupertinoIcons.fullscreen;
  static const IconData fullscreenDisableIcon = CupertinoIcons.fullscreen_exit;
  static const IconData overflowMenuIcon =
      CupertinoIcons.ellipsis_vertical_circle;
  static const IconData pictureInPictureModeIcon =
      CupertinoIcons.square_on_square;
  static const IconData videoPlaybackSpeedIcon = CupertinoIcons.speedometer;
  static const IconData videoQualitiesIcon = CupertinoIcons.tv;
  static const IconData videoSubtitlesIcon = CupertinoIcons.captions_bubble;
  static const IconData videoAudioTrackIcon = CupertinoIcons.music_note;

  // Video/Shorts icons
  static const IconData likeIcon = CupertinoIcons.heart;
  static const IconData likeIconFill = CupertinoIcons.heart_circle_fill;
  static const IconData commentIcon = CupertinoIcons.bubble_left_bubble_right;
  static const IconData commentIconFill =
      CupertinoIcons.bubble_left_bubble_right_fill;
  static const IconData saveIcon = CupertinoIcons.bookmark;
  static const IconData saveIconFill = CupertinoIcons.bookmark_fill;
  static const IconData shareIcon = CupertinoIcons.share;
  static const IconData shareIconFill = CupertinoIcons.share_solid;
  static const IconData playPreviousShortIcon = CupertinoIcons.chevron_up;
  static const IconData playNextShortIcon = CupertinoIcons.chevron_down;
  static const IconData playPreviousVideoIcon = CupertinoIcons.backward_end;
  static const IconData playPreviousVideoIconFill =
      CupertinoIcons.backward_end_fill;
  static const IconData playNextVideoIcon = CupertinoIcons.forward_end;
  static const IconData playNextVideoIconFill = CupertinoIcons.forward_end_fill;
  static const IconData queueVideoIcon =
      CupertinoIcons.rectangle_stack_badge_plus;
  static const IconData queueVideoIconFill =
      CupertinoIcons.rectangle_stack_fill_badge_plus;

  // User actions
  static const IconData deleteIcon = CupertinoIcons.delete_solid;
  static const IconData deleteIconFill = CupertinoIcons.delete_simple;
  static const IconData editIcon = CupertinoIcons.square_pencil;
  static const IconData editIconFill = CupertinoIcons.square_pencil_fill;
  static const IconData deactivateUserAccountIcon =
      CupertinoIcons.person_crop_circle_badge_xmark;
  static const IconData deactivateUserAccountIconFill =
      CupertinoIcons.person_crop_circle_fill_badge_xmark;

  // Toggle theme icons
  static const IconData toggleLightModeIcon =
      CupertinoIcons.bubble_left_bubble_right;
  static const IconData toggleDarkModeIcon = CupertinoIcons.moon_stars;

  // Picture-in-Picture
  static const IconData miniplayerIcon = CupertinoIcons.viewfinder;

  // filter
  static const IconData filterIcon = CupertinoIcons.slider_horizontal_3;

  // Tab group icons
  static const IconData allVideosIcon = CupertinoIcons.rectangle_3_offgrid;
  static const IconData allVideosIconFill =
      CupertinoIcons.rectangle_3_offgrid_fill;
  static const IconData shortVideosIcon = CupertinoIcons.play_circle;
  static const IconData shortVideosIconFill = CupertinoIcons.play_circle_fill;
  static const IconData longVideosIcon = CupertinoIcons.play_rectangle;
  static const IconData longVideosIconFill = CupertinoIcons.play_rectangle_fill;
}
