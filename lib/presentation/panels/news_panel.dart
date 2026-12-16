import 'package:material_ui/material_ui.dart';

import '../../core/time/clock.dart';
import '../../domain/entities/news.dart';
import '../../domain/services/relative_time.dart';
import '../controllers/news_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/controls.dart';
import '../widgets/panel_frame.dart';

/// Notícias: abas de fontes, busca por tema e lista de manchetes.
class NewsPanel extends StatefulWidget {
  const NewsPanel({
    super.key,
    required this.news,
    required this.onClose,
    this.onDragStart,
    this.clock = const SystemClock(),
  });

  final NewsController news;
  final VoidCallback onClose;
  final GestureDragStartCallback? onDragStart;
  final Clock clock;

  @override
  State<NewsPanel> createState() => _NewsPanelState();
}

class _NewsPanelState extends State<NewsPanel> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final news = widget.news;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PanelHeader(title: 'Notícias', onClose: widget.onClose, onDragStart: widget.onDragStart),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final s in news.sources)
                TabChip(label: s.label, active: news.activeSourceId == s.id, onTap: () => news.select(s)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: BuddyTextField(
                  controller: _query,
                  hint: 'Buscar um tema… (ex: pix, ia, banco central)',
                  onSubmitted: news.search,
                ),
              ),
              const SizedBox(width: 6),
              FillButton(label: 'Buscar', onTap: () => news.search(_query.text)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(child: _list(news)),
      ],
    );
  }

  Widget _list(NewsController news) {
    if (news.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(26),
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.clay),
          ),
        ),
      );
    }
    final error = news.error;
    if (error != null) return EmptyMessage(error);
    if (news.items.isEmpty) return const EmptyMessage('Nada por aqui. Tente outra aba ou um tema na busca.');
    final now = widget.clock.now();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      itemCount: news.items.length,
      itemBuilder: (_, i) => _NewsTile(item: news.items[i], now: now, onOpen: news.openItem),
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.item, required this.now, required this.onOpen});

  final NewsItem item;
  final DateTime now;
  final Future<bool> Function(NewsItem) onOpen;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (item.source.isNotEmpty) item.source,
      RelativeTime.format(item.date, now: now),
    ].where((e) => e.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => onOpen(item),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppText.body(13, weight: FontWeight.w600, height: 1.35)),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(meta, style: AppText.body(11, color: AppColors.inkSoft)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
