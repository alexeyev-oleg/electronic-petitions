import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// Transitional adapter: the old names now point at the design tokens, so screens
/// get the unified palette before they are rewritten (stages 3.4b, 3.4c). New code
/// should use [DsColors], [DsStatus] and [DsText] directly.
abstract final class AppColors {
  static const terracotta = DsColors.brand;
  static const graphite = DsColors.text;
  static const primary = DsColors.action;
  static const primaryDark = DsColors.text;
  // The teal secondary was removed from the palette; a neutral stands in.
  static const secondary = DsColors.textSecondary;
  static const surfaceMuted = DsColors.bg;
  static const outline = DsColors.border;
  static const textMuted = DsColors.textSecondary;

  // Status accents used as icon / text colours: the dark `fg` of the meaning.
  static final statusPending = DsStatus.review.fg;
  static final statusActive = DsStatus.active.fg;
  static final statusSuccess = DsStatus.success.fg;
  static final statusNeutral = DsStatus.neutral.fg;
  static final statusWarning = DsStatus.danger.fg;

  static Color statusColor(String status) => DsStatus.colorsOf(status).fg;

  static Color statusBackground(String status) => DsStatus.colorsOf(status).bg;
}
