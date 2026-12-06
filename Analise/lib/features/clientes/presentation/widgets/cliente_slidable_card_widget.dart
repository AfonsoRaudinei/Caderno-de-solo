import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';
import 'package:soloforte/features/clientes/presentation/widgets/cliente_card_widget.dart';

/// Card de cliente com ações de swipe (Excluir / Editar / Compartilhar token).
///
/// Sem [DismissiblePane]: arrastar até o fim só revela os botões — exclusão
/// exige toque explícito + confirmação.
class ClienteSlidableCardWidget extends StatelessWidget {
  const ClienteSlidableCardWidget({
    super.key,
    required this.cliente,
    required this.onTap,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final ClienteEntity cliente;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final shareBackground =
        palette.isDark ? palette.surfaceAlt : AppColors.textSecond;

    return Slidable(
      key: ValueKey('cliente-slidable-${cliente.id}'),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.48,
        children: [
          SlidableAction(
            onPressed: (actionContext) {
              Slidable.of(actionContext)?.close();
              onDelete();
            },
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
          ),
          SlidableAction(
            onPressed: (actionContext) {
              Slidable.of(actionContext)?.close();
              onEdit();
            },
            backgroundColor: palette.accent,
            foregroundColor: Colors.white,
            icon: Icons.edit_outlined,
          ),
          SlidableAction(
            onPressed: (actionContext) {
              Slidable.of(actionContext)?.close();
              onShare();
            },
            backgroundColor: shareBackground,
            foregroundColor: Colors.white,
            icon: Icons.share_outlined,
          ),
        ],
      ),
      child: ClienteCardWidget(
        cliente: cliente,
        onTap: onTap,
      ),
    );
  }
}
