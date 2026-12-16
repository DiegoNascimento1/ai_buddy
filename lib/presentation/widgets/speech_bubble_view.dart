import 'package:material_ui/material_ui.dart';

import '../controllers/assistant_controller.dart';
import '../theme/app_theme.dart';
import 'controls.dart';

/// Balão de fala do mascote (com copiar e 👍/👎 quando for uma dica).
class SpeechBubbleView extends StatelessWidget {
  const SpeechBubbleView({
    super.key,
    required this.bubble,
    required this.visible,
    required this.onClose,
    required this.onCopy,
    required this.onRate,
  });

  final SpeechBubble? bubble;
  final bool visible;
  final VoidCallback onClose;
  final VoidCallback onCopy;
  final void Function({required bool liked}) onRate;

  @override
  Widget build(BuildContext context) {
    final b = bubble;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        alignment: Alignment.bottomRight,
        scale: visible ? 1 : 0.7,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: visible ? 1 : 0,
          child: b == null
              ? const SizedBox.shrink()
              : Semantics(
                  liveRegion: true,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 230),
                    padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
                    decoration: BoxDecoration(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: kCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                b.label.toUpperCase(),
                                style: AppText.display(10.5, color: AppColors.clayDark).copyWith(letterSpacing: 0.8),
                              ),
                            ),
                            IconTap(icon: Icons.close, tooltip: 'Fechar', onTap: onClose, size: 15),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(b.text, style: AppText.body(13.5, height: 1.45)),
                        if (b.rateable) ...[
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Text('Útil?', style: AppText.body(11, color: AppColors.inkSoft)),
                              const Spacer(),
                              IconTap(
                                icon: Icons.copy_rounded,
                                tooltip: 'Copiar',
                                onTap: onCopy,
                                color: AppColors.clayDark,
                              ),
                              const SizedBox(width: 12),
                              IconTap(
                                icon: Icons.thumb_up_alt_outlined,
                                tooltip: 'Gostei',
                                onTap: () => onRate(liked: true),
                                color: AppColors.clayDark,
                              ),
                              const SizedBox(width: 12),
                              IconTap(
                                icon: Icons.thumb_down_alt_outlined,
                                tooltip: 'Não gostei',
                                onTap: () => onRate(liked: false),
                                color: AppColors.clayDark,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
