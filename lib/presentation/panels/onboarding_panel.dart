import 'package:material_ui/material_ui.dart';

import '../controllers/assistant_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/controls.dart';
import '../widgets/panel_frame.dart';

/// Boas-vindas (1ª execução): o usuário escolhe temas de interesse.
class OnboardingPanel extends StatelessWidget {
  const OnboardingPanel({super.key, required this.assistant, required this.categories, this.onDragStart});

  final AssistantController assistant;
  final List<String> categories;
  final GestureDragStartCallback? onDragStart;

  @override
  Widget build(BuildContext context) {
    final chosen = assistant.onboardingChoices;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PanelHeader(title: 'Bem-vindo!', onClose: assistant.finishOnboarding, onDragStart: onDragStart),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            children: [
              Text('Sobre o que você curte saber?', style: AppText.body(13.5, weight: FontWeight.w600)),
              Text(
                'Escolha alguns temas — vou priorizar dicas assim nos balões. Dá pra mudar quando quiser.',
                style: AppText.body(11.5, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in categories)
                    ToggleChip(label: c, on: chosen.contains(c), onTap: () => assistant.toggleOnboardingChoice(c)),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FillButton(label: 'Começar', onTap: assistant.finishOnboarding),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
