import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_detail_palette.dart';

class AnaliseFieldRow extends StatelessWidget {
  const AnaliseFieldRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    this.fieldKey,
    this.onTap,
    this.showEditHint = false,
    this.hasError = false,
    this.hasWarning = false,
  });

  final String label;
  final String value;
  final AnaliseDetailPalette palette;
  final String? fieldKey;
  final VoidCallback? onTap;
  final bool showEditHint;
  final bool hasError;
  final bool hasWarning;

  @override
  Widget build(BuildContext context) {
    final isVazio =
        value.isEmpty || value == '-' || value == 'N/A' || value == 'null';
    final statusColor =
        hasError ? AppColors.error : (hasWarning ? AppColors.warning : null);

    final row = Padding(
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
              isVazio ? 'Não informado' : value,
              textAlign: TextAlign.right,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: statusColor ??
                    (isVazio ? Colors.orange : palette.valueText),
              ),
            ),
          ),
          if (showEditHint && onTap != null) ...[
            const SizedBox(width: 6),
            Icon(Icons.edit_outlined, size: 14, color: palette.editIcon),
          ],
        ],
      ),
    );

    if (onTap == null) return row;

    return InkWell(
      key: fieldKey == null ? null : ValueKey('edit_row_$fieldKey'),
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: row,
    );
  }
}
