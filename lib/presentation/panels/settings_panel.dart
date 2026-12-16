import 'package:material_ui/material_ui.dart';

import '../../data/catalogs/news_catalog.dart';
import '../../domain/entities/buddy_config.dart';
import '../../domain/services/interest_profile.dart';
import '../controllers/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/controls.dart';
import '../widgets/panel_frame.dart';

/// Configurações: dicas, perfil, fontes de notícia, feeds e dicas próprias.
class SettingsPanel extends StatefulWidget {
  const SettingsPanel({
    super.key,
    required this.config,
    required this.settings,
    required this.tipCategories,
    required this.onClose,
    this.onDragStart,
    this.onQuit,
  });

  final BuddyConfig config;
  final SettingsController settings;
  final List<String> tipCategories;
  final VoidCallback onClose;
  final GestureDragStartCallback? onDragStart;

  /// "Sair do AI Buddy" (só no desktop).
  final VoidCallback? onQuit;

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  final _feedUrl = TextEditingController();
  final _tip = TextEditingController();
  final _opml = TextEditingController();
  bool _showOpml = false;
  String? _feedError;

  @override
  void dispose() {
    _feedUrl.dispose();
    _tip.dispose();
    _opml.dispose();
    super.dispose();
  }

  void _addFeed() {
    final ok = widget.settings.addFeed(_feedUrl.text);
    setState(() => _feedError = ok ? null : 'Use uma URL http(s) válida que ainda não esteja na lista.');
    if (ok) _feedUrl.clear();
  }

  void _addTip() {
    widget.settings.addCustomTip(_tip.text);
    _tip.clear();
  }

  void _importOpml() {
    final added = widget.settings.importOpml(_opml.text);
    if (added == 0) return; // mantém o campo para o usuário conferir/colar de novo
    setState(() {
      _opml.clear();
      _showOpml = false;
    });
  }

  Future<void> _exportOpml() async {
    final opml = await widget.settings.exportOpml();
    if (!mounted) return;
    setState(() {
      _opml.text = opml;
      _showOpml = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final s = widget.settings;
    final muted = AppText.body(11, color: AppColors.inkSoft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PanelHeader(title: 'Configurações', onClose: widget.onClose, onDragStart: widget.onDragStart),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            children: [
              SwitchRow(
                title: 'Dicas automáticas',
                subtitle: 'Aparecem de tempos em tempos',
                value: cfg.tipsEnabled,
                onChanged: s.setTipsEnabled,
              ),
              SwitchRow(
                title: 'Modo silencioso',
                subtitle: 'Pausa todas as dicas espontâneas',
                value: cfg.muted,
                onChanged: s.setMuted,
              ),
              SwitchRow(
                title: 'Diário do dia',
                subtitle: 'Registre o que fez e gere um relatório (local)',
                value: cfg.dayLogEnabled,
                onChanged: s.setDayLogEnabled,
              ),
              if (s.overlaySupported)
                SwitchRow(
                  title: 'Bolha flutuante',
                  subtitle: 'Mostra o Buddy sobre outros apps',
                  value: s.overlayOn,
                  onChanged: s.setOverlay,
                ),
              const SectionTitle(
                title: 'Frequência das dicas',
                description: 'De quanto em quanto tempo aparece uma dica nova (padrão: 1 dia)',
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (hours, label) in SettingsController.tipIntervals)
                    TabChip(label: label, active: cfg.tipIntervalHours == hours, onTap: () => s.setTipInterval(hours)),
                ],
              ),
              SwitchRow(
                title: 'Dica do dia',
                subtitle: 'A mesma dica o dia todo (muda à meia-noite)',
                value: cfg.dailyTip,
                onChanged: s.setDailyTip,
              ),
              const SectionTitle(
                title: 'Seu perfil de interesses',
                description: 'O que o AI Buddy aprendeu do seu uso (👍 nos balões + notícias abertas)',
              ),
              _ProfileView(interest: cfg.interest, onReset: s.resetProfile),
              const SectionTitle(
                title: 'Tipos de notícia',
                description: 'Temas do Google Notícias que aparecem em abas',
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in NewsCatalog.topics)
                    ToggleChip(label: t.label, on: !cfg.disabledTabs.contains(t.id), onTap: () => s.toggleTopic(t.id)),
                ],
              ),
              const SectionTitle(
                title: 'Fornecedores',
                description: 'Veículos de imprensa — ligue os que quiser ver em abas',
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in NewsCatalog.providers)
                    ToggleChip(
                      label: p.label,
                      on: cfg.enabledProviders.contains(p.id),
                      onTap: () => s.toggleProvider(p.id),
                    ),
                ],
              ),
              const SectionTitle(
                title: 'Meus feeds RSS',
                description: 'Cole qualquer URL de RSS para adicionar uma fonte',
              ),
              Row(
                children: [
                  Expanded(
                    child: BuddyTextField(
                      controller: _feedUrl,
                      hint: 'https://exemplo.com/feed.xml',
                      onSubmitted: (_) => _addFeed(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FillButton(label: 'Adicionar', onTap: _addFeed),
                ],
              ),
              if (_feedError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_feedError!, style: AppText.body(11, color: AppColors.clayDark)),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextAction(
                    label: _showOpml ? 'Cancelar' : 'Importar OPML',
                    onTap: () => setState(() => _showOpml = !_showOpml),
                  ),
                  const SizedBox(width: 16),
                  TextAction(label: 'Exportar OPML', onTap: _exportOpml),
                ],
              ),
              if (_showOpml) ...[
                const SizedBox(height: 6),
                BuddyTextField(
                  controller: _opml,
                  hint: 'Cole aqui o conteúdo do arquivo .opml',
                  minLines: 2,
                  maxLines: 4,
                  fontSize: 11.5,
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: FillButton(label: 'Importar', onTap: _importOpml),
                ),
              ],
              const SizedBox(height: 8),
              if (cfg.customFeeds.isEmpty)
                Text('Nenhum feed próprio ainda.', style: muted)
              else
                for (final f in cfg.customFeeds)
                  RemovableTile(text: '${f.label} · ${f.url}', onRemove: () => s.removeFeed(f)),
              SectionTitle(title: 'Dicas nos balões', description: 'Categorias que podem aparecer nos balões'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in widget.tipCategories)
                    ToggleChip(label: c, on: !cfg.disabledTipCats.contains(c), onTap: () => s.toggleTipCategory(c)),
                ],
              ),
              const SectionTitle(
                title: 'Minhas dicas',
                description: 'Escreva suas próprias dicas — entram no sorteio dos balões',
              ),
              Row(
                children: [
                  Expanded(
                    child: BuddyTextField(
                      controller: _tip,
                      hint: 'Ex.: Salve o trabalho antes do café ☕',
                      onSubmitted: (_) => _addTip(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FillButton(label: 'Adicionar', onTap: _addTip),
                ],
              ),
              const SizedBox(height: 8),
              if (cfg.customTips.isEmpty)
                Text('Nenhuma dica sua ainda.', style: muted)
              else
                for (var i = 0; i < cfg.customTips.length; i++)
                  RemovableTile(text: cfg.customTips[i], maxLines: 2, onRemove: () => s.removeCustomTip(i)),
              const SizedBox(height: 14),
              if (widget.onQuit != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: widget.onQuit,
                    icon: const Icon(Icons.power_settings_new, size: 16, color: AppColors.clayDark),
                    label: Text('Sair do AI Buddy', style: AppText.body(12.5, color: AppColors.clayDark)),
                  ),
                ),
              Text('As notícias são reais via RSS em todas as plataformas.', style: muted),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ranking visual do perfil de interesses aprendido.
class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.interest, required this.onReset});

  final Map<String, double> interest;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final top = InterestProfile.ranking(interest);
    if (top.isEmpty) {
      return Text(
        'Ainda aprendendo — curta 👍 algumas dicas e abra notícias.',
        style: AppText.body(11.5, color: AppColors.inkSoft),
      );
    }
    final maxAbs = top.map((e) => e.value.abs()).fold<double>(1, (m, v) => v > m ? v : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in top)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(e.key, style: AppText.body(12), overflow: TextOverflow.ellipsis),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (e.value.abs() / maxAbs).clamp(0.06, 1.0),
                      minHeight: 7,
                      backgroundColor: AppColors.clay.withValues(alpha: 0.10),
                      color: e.value >= 0 ? AppColors.clay : AppColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        TextAction(label: 'Reiniciar perfil', onTap: onReset),
      ],
    );
  }
}
