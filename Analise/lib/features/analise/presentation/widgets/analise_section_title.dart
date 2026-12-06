import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_detail_palette.dart';

class AnaliseSectionTitle extends StatelessWidget {
  const AnaliseSectionTitle({
    super.key,
    required this.title,
    required this.palette,
  });

  final String title;
  final AnaliseDetailPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Text(
        title,
        style: AppTextStyles.label.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: palette.sectionText,
        ),
      ),
    );
  }
}
