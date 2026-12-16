import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'controls.dart';

/// Cartão animado que ocupa a superfície inteira quando um painel está aberto.
class PanelCard extends StatelessWidget {
  const PanelCard({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      left: 12,
      right: 12,
      top: 12,
      bottom: 12,
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 240),
            opacity: visible ? 1 : 0,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              scale: visible ? 1 : 0.98,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(kRadius),
                  boxShadow: kCardShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho dos painéis: título, botão fechar e área de arrasto da janela.
class PanelHeader extends StatelessWidget {
  const PanelHeader({super.key, required this.title, required this.onClose, this.onDragStart});

  final String title;
  final VoidCallback onClose;
  final GestureDragStartCallback? onDragStart;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: onDragStart,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 10, 10),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.status,
                boxShadow: [BoxShadow(color: AppColors.status.withValues(alpha: 0.25), spreadRadius: 3)],
              ),
            ),
            const SizedBox(width: 8),
            Semantics(header: true, child: Text(title, style: AppText.display(15))),
            const Spacer(),
            IconTap(icon: Icons.close, tooltip: 'Fechar', onTap: onClose),
          ],
        ),
      ),
    );
  }
}
