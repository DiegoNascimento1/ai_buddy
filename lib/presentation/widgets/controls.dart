import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pequenos componentes visuais compartilhados pelos painéis.

/// Chip de seleção única (abas de notícia, frequência das dicas).
class TabChip extends StatelessWidget {
  const TabChip({super.key, required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppColors.clay : AppColors.clay.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: AppText.display(11.5, weight: FontWeight.w700, color: active ? Colors.white : AppColors.clayDark),
          ),
        ),
      ),
    );
  }
}

/// Chip liga/desliga (✓ quando ligado, + quando desligado).
class ToggleChip extends StatelessWidget {
  const ToggleChip({super.key, required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: on ? AppColors.clay : AppColors.clay.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(on ? Icons.check : Icons.add, size: 13, color: on ? Colors.white : AppColors.clayDark),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppText.display(11.5, weight: FontWeight.w700, color: on ? Colors.white : AppColors.clayDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo de texto no estilo do app.
class BuddyTextField extends StatelessWidget {
  const BuddyTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.onSubmitted,
    this.minLines,
    this.maxLines = 1,
    this.fontSize = 12.5,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;
  final int? minLines;
  final int maxLines;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onSubmitted: onSubmitted,
      minLines: minLines,
      maxLines: maxLines,
      style: AppText.body(fontSize),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppText.body(fontSize, color: AppColors.inkSoft),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        filled: true,
        fillColor: AppColors.ivory,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.clayDark.withValues(alpha: 0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.clay),
        ),
      ),
    );
  }
}

/// Botão preenchido (ação principal de cada linha).
class FillButton extends StatelessWidget {
  const FillButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.clay,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Text(label, style: AppText.display(12, color: Colors.white)),
        ),
      ),
    );
  }
}

/// Link de texto (ações secundárias).
class TextAction extends StatelessWidget {
  const TextAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          label,
          style: AppText.body(11.5, weight: FontWeight.w600, color: AppColors.clayDark),
        ),
      ),
    );
  }
}

/// Linha de preferência com título, subtítulo e interruptor.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body(13)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.body(11, color: AppColors.inkSoft)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeThumbColor: Colors.white, activeTrackColor: AppColors.clay),
        ],
      ),
    );
  }
}

/// Título + descrição de uma seção dos painéis.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.body(13, weight: FontWeight.w600)),
          Text(description, style: AppText.body(11, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

/// Item removível de uma lista (feeds, dicas próprias).
class RemovableTile extends StatelessWidget {
  const RemovableTile({super.key, required this.text, required this.onRemove, this.maxLines = 1});

  final String text;
  final VoidCallback onRemove;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: AppColors.ivory, borderRadius: BorderRadius.circular(9)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(11.5, color: AppColors.inkSoft),
            ),
          ),
          IconTap(icon: Icons.close, tooltip: 'Remover', onTap: onRemove, color: AppColors.clayDark, size: 16),
        ],
      ),
    );
  }
}

/// Ícone clicável compacto, com rótulo de acessibilidade.
class IconTap extends StatelessWidget {
  const IconTap({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 18,
    this.color = AppColors.inkSoft,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }
}

/// Mensagem centralizada para estados vazios/erro.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppText.body(12.5, color: AppColors.inkSoft),
        ),
      ),
    );
  }
}
