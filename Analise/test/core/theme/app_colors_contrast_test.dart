import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/core/theme/app_colors.dart';

double _lin(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(Color color) {
  final argb = color.toARGB32();
  final r = ((argb >> 16) & 0xFF) / 255;
  final g = ((argb >> 8) & 0xFF) / 255;
  final b = (argb & 0xFF) / 255;
  return 0.2126 * _lin(r) + 0.7152 * _lin(g) + 0.0722 * _lin(b);
}

double contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('cinza secundário lê no branco e no gelo', () {
    expect(
      contrast(AppColors.textSecond, AppColors.bgPrimary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppColors.textSecond, AppColors.bgSecondary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppColors.textTertiary, AppColors.bgSecondary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('branco lê sobre a cor vibrante', () {
    expect(
      contrast(Colors.white, AppColors.vibrant),
      greaterThanOrEqualTo(4.5),
    );
  });
}
