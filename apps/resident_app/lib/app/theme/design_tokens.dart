// GENERATED FILE - DO NOT EDIT BY HAND.
// Source: shared/design/tokens.json. Generator: scripts/generate-design-tokens.py.
// Change a value in the source, then run the generator.
// ignore_for_file: public_member_api_docs

import 'package:flutter/painting.dart';

/// Base and terracotta colours (docs/design/style.md).
abstract final class DsColors {
  static const text = Color(0xFF2B2B2B);
  static const textSecondary = Color(0xFF5E5954);
  static const bg = Color(0xFFF4F2EF);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE4E0DA);
  static const borderStrong = Color(0xFF8A847D);
  static const focus = Color(0xFF2B2B2B);
  static const error = Color(0xFFB3261E);
  static const inverse = Color(0xFF2B2B2B);
  static const onInverse = Color(0xFFFFFFFF);
  static const brandOnInverse = Color(0xFFE7A27F);
  static const onInverseMuted = Color(0xFFC9C5C0);
  static const errorOnInverse = Color(0xFFFFB4A8);
  static const brand = Color(0xFFC6643C);
  static const action = Color(0xFFAE5834);
  static const actionPressed = Color(0xFF9A4B2B);
  static const onAction = Color(0xFFFFFFFF);
  static const link = Color(0xFF9A4B2B);
  static const brandTint = Color(0xFFF8E6DC);
  static const onInverseLine = Color(0x1FFFFFFF);
  static const scrim = Color(0x732B2B2B);
}

/// The five status meanings, the same in every client.
enum DsStatusMeaning { neutral, review, active, success, danger }

/// Chip colours of one status meaning: dark text on a light tint plus a dot.
class DsStatusColors {
  const DsStatusColors({required this.fg, required this.bg, required this.dot});

  final Color fg;
  final Color bg;
  final Color dot;
}

abstract final class DsStatus {
  static const neutral = DsStatusColors(
    fg: Color(0xFF4A4641),
    bg: Color(0xFFECE9E4),
    dot: Color(0xFF8A847D),
  );
  static const review = DsStatusColors(
    fg: Color(0xFF7A4B00),
    bg: Color(0xFFFBEED3),
    dot: Color(0xFFD9900F),
  );
  static const active = DsStatusColors(
    fg: Color(0xFF8F4022),
    bg: Color(0xFFF8E6DC),
    dot: Color(0xFFC6643C),
  );
  static const success = DsStatusColors(
    fg: Color(0xFF1E6A41),
    bg: Color(0xFFE2F1E7),
    dot: Color(0xFF2F8F5B),
  );
  static const danger = DsStatusColors(
    fg: Color(0xFFA3261D),
    bg: Color(0xFFFBE5E2),
    dot: Color(0xFFC8382C),
  );

  static const Map<DsStatusMeaning, DsStatusColors> byMeaning = {
    DsStatusMeaning.neutral: neutral,
    DsStatusMeaning.review: review,
    DsStatusMeaning.active: active,
    DsStatusMeaning.success: success,
    DsStatusMeaning.danger: danger,
  };

  /// Status key -> meaning. A key missing here falls back to neutral.
  static const Map<String, DsStatusMeaning> keyMeaning = {
    'draft': DsStatusMeaning.neutral,
    'merged': DsStatusMeaning.neutral,
    'merged_with_existing_case': DsStatusMeaning.neutral,
    'validated_no_action': DsStatusMeaning.neutral,
    'not_started': DsStatusMeaning.neutral,
    'moderation_review': DsStatusMeaning.review,
    'municipal_review': DsStatusMeaning.review,
    'triage': DsStatusMeaning.review,
    'review_required': DsStatusMeaning.review,
    'pending': DsStatusMeaning.review,
    'manual_review': DsStatusMeaning.review,
    'submitted': DsStatusMeaning.review,
    'submitted_with_media': DsStatusMeaning.review,
    'published': DsStatusMeaning.active,
    'in_progress': DsStatusMeaning.active,
    'dispatch_task': DsStatusMeaning.active,
    'field_in_progress': DsStatusMeaning.active,
    'implemented': DsStatusMeaning.success,
    'resolved': DsStatusMeaning.success,
    'validated': DsStatusMeaning.success,
    'validated_warning': DsStatusMeaning.success,
    'validated_fine': DsStatusMeaning.success,
    'approved': DsStatusMeaning.success,
    'rejected': DsStatusMeaning.danger,
    'invalid': DsStatusMeaning.danger,
  };

  static DsStatusMeaning meaningOf(String statusKey) =>
      keyMeaning[statusKey.trim().toLowerCase()] ?? DsStatusMeaning.neutral;

  static DsStatusColors colorsOf(String statusKey) =>
      byMeaning[meaningOf(statusKey)]!;
}

abstract final class DsFont {
  static const family = 'Rubik';
  static const arabicLineHeight = 1.7;
  static const minSize = 12.0;
}

/// Text scale. Flutter sizes are logical pixels; `height` is line / size.
abstract final class DsText {
  // display: public site hero only, not used in the apps.
  static const title = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w600,
  );
  static const section = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w600,
  );
  static const cardTitle = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );
  static const button = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w500,
  );
  static const caption = TextStyle(
    fontFamily: DsFont.family,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Extra letter spacing for an uppercase caption (0.06em).
  static const captionUppercaseLetterSpacing = 0.72;

  /// Flutter TextTheme slot -> style.
  static const Map<String, TextStyle> byTextThemeSlot = {
    'headlineSmall': title,
    'titleLarge': section,
    'titleMedium': cardTitle,
    'bodyLarge': body,
    'bodyMedium': bodySmall,
    'labelLarge': label,
    'labelSmall': caption,
  };
}

abstract final class DsSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xl2 = 48;
}

abstract final class DsRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

abstract final class DsShadow {
  static const sm = <BoxShadow>[
    BoxShadow(color: Color(0x0F2B2B2B), offset: Offset(0, 2), blurRadius: 8),
  ];
  static const md = <BoxShadow>[
    BoxShadow(color: Color(0x142B2B2B), offset: Offset(0, 8), blurRadius: 24),
  ];
}

/// Minimum touch size: 48 dp in the apps (touchWeb is for reference).
abstract final class DsSize {
  static const double touchWeb = 44;
  static const double touchApp = 48;
  static const double controlHeight = 48;
  static const double controlHeightSmall = 44;
  static const double borderWidth = 1;
  static const double errorBorderWidth = 2;
  static const double focusRingWidth = 2;
  static const double focusRingOffset = 2;
  static const double progressHeight = 8;
  static const double formMaxWidth = 420;
  static const double avatar = 72;
  static const double avatarMark = 44;
}
