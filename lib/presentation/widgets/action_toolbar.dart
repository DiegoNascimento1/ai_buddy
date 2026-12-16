import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Um botão da barra lateral.
class ToolbarAction {
  const ToolbarAction({required this.icon, required this.label, required this.onTap, this.active = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
}

/// Coluna de botões redondos ao lado do mascote (aparece com duplo toque).
class ActionToolbar extends StatelessWidget {
  const ActionToolbar({super.key, required this.visible, required this.actions});

  final bool visible;
  final List<ToolbarAction> actions;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible, // escondidos não capturam toque
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: visible ? 1 : 0,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            alignment: Alignment.bottomRight,
            scale: visible ? 1 : 0.6,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final a in actions) Padding(padding: const EdgeInsets.only(bottom: 7), child: _RoundButton(a)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(this.action);

  final ToolbarAction action;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: action.label,
      child: Semantics(
        button: true,
        label: action.label,
        selected: action.active,
        child: Material(
          color: action.active ? AppColors.clay : AppColors.ivory,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: action.onTap,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: kCardShadow),
              child: Icon(action.icon, size: 19, color: action.active ? Colors.white : AppColors.clayDark),
            ),
          ),
        ),
      ),
    );
  }
}
