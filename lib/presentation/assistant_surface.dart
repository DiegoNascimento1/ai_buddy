import 'package:material_ui/material_ui.dart';

import '../core/time/clock.dart';
import 'controllers/assistant_controller.dart';
import 'controllers/config_controller.dart';
import 'controllers/diary_controller.dart';
import 'controllers/news_controller.dart';
import 'controllers/settings_controller.dart';
import 'mascot/mascot_view.dart';
import 'panels/diary_panel.dart';
import 'panels/news_panel.dart';
import 'panels/onboarding_panel.dart';
import 'panels/settings_panel.dart';
import 'theme/app_theme.dart';
import 'widgets/action_toolbar.dart';
import 'widgets/panel_frame.dart';
import 'widgets/speech_bubble_view.dart';

/// Superfície principal: compõe mascote, balão, barra de ações e painéis.
///
/// Não guarda estado nem regra de negócio — só liga os controllers aos widgets.
class AssistantSurface extends StatelessWidget {
  const AssistantSurface({
    super.key,
    required this.floating,
    required this.config,
    required this.assistant,
    required this.news,
    required this.diary,
    required this.settings,
    required this.tipCategories,
    this.clock = const SystemClock(),
  });

  /// `true` = janela flutuante transparente (desktop); `false` = tela cheia.
  final bool floating;
  final ConfigController config;
  final AssistantController assistant;
  final NewsController news;
  final DiaryController diary;
  final SettingsController settings;
  final List<String> tipCategories;
  final Clock clock;

  void _toggleNews() {
    assistant.togglePanel(AssistantPanel.news);
    if (assistant.panel == AssistantPanel.news) news.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([config, assistant, news, diary, settings]),
      builder: (context, _) {
        final panel = assistant.panel;
        final drag = assistant.canControlWindow ? (DragStartDetails _) => assistant.startDragging() : null;
        return ColoredBox(
          color: floating ? Colors.transparent : AppColors.paper,
          child: Stack(
            children: [
              PanelCard(
                visible: panel == AssistantPanel.news,
                child: NewsPanel(news: news, onClose: assistant.closePanel, onDragStart: drag, clock: clock),
              ),
              PanelCard(
                visible: panel == AssistantPanel.settings,
                child: SettingsPanel(
                  config: config.config,
                  settings: settings,
                  tipCategories: tipCategories,
                  onClose: assistant.closePanel,
                  onDragStart: drag,
                  onQuit: assistant.canControlWindow ? assistant.quit : null,
                ),
              ),
              PanelCard(
                visible: panel == AssistantPanel.onboarding,
                child: OnboardingPanel(assistant: assistant, categories: tipCategories, onDragStart: drag),
              ),
              PanelCard(
                visible: panel == AssistantPanel.diary,
                child: DiaryPanel(diary: diary, onClose: assistant.closePanel, onDragStart: drag),
              ),
              // Mascote e botões só aparecem sem painel aberto: o painel ocupa a
              // janela inteira e nada compete com ele no layout.
              if (panel == AssistantPanel.none) ...[
                Positioned(
                  right: 166, // à esquerda do mascote (~150px a partir de right: 8)
                  bottom: 14,
                  child: ActionToolbar(visible: assistant.buttonsVisible, actions: _actions(panel)),
                ),
                Positioned(
                  right: 8,
                  bottom: 2,
                  child: MascotView(
                    size: 150,
                    talking: assistant.talking,
                    waveTick: assistant.waveTick,
                    onTap: assistant.showTip,
                    onDoubleTap: assistant.toggleButtons,
                    onPanStart: drag,
                  ),
                ),
              ],
              // O balão fica por último na Stack: sempre por cima de tudo.
              Positioned(
                right: 118,
                bottom: 96,
                child: SpeechBubbleView(
                  bubble: assistant.bubble,
                  visible: assistant.bubbleVisible,
                  onClose: assistant.closeBubble,
                  onCopy: assistant.copyBubble,
                  onRate: assistant.rateCurrentTip,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<ToolbarAction> _actions(AssistantPanel panel) => [
    ToolbarAction(icon: Icons.lightbulb_outline, label: 'Dica', onTap: assistant.showTip),
    ToolbarAction(icon: Icons.feed_outlined, label: 'Notícias', onTap: _toggleNews),
    ToolbarAction(
      icon: Icons.settings_outlined,
      label: 'Configurações',
      onTap: () => assistant.togglePanel(AssistantPanel.settings),
    ),
    if (config.config.dayLogEnabled)
      ToolbarAction(
        icon: Icons.event_note_outlined,
        label: 'Diário do dia',
        onTap: () => assistant.togglePanel(AssistantPanel.diary),
      ),
    if (assistant.canControlWindow) ToolbarAction(icon: Icons.remove, label: 'Minimizar', onTap: assistant.minimize),
  ];
}
