import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';

class AnaliseHeaderInfoLine extends StatelessWidget {
  const AnaliseHeaderInfoLine({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.trim().isEmpty ? 'Não informado' : value.trim();

    final line = Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        '$label: $displayValue',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    if (onTap == null) return line;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: line,
    );
  }
}
