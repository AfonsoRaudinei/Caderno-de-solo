import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_detail_palette.dart';

class AnaliseMapActionRow extends StatelessWidget {
  const AnaliseMapActionRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final String value;
  final AnaliseDetailPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('select_location_on_map'),
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: palette.mutedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.valueText,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.map_outlined, size: 16, color: palette.editIcon),
          ],
        ),
      ),
    );
  }
}
