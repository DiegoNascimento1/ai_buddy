import 'package:material_ui/material_ui.dart';

import '../controllers/diary_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/controls.dart';
import '../widgets/panel_frame.dart';

/// "Diário do dia": anotar o que foi feito e copiar o relatório.
class DiaryPanel extends StatefulWidget {
  const DiaryPanel({super.key, required this.diary, required this.onClose, this.onDragStart});

  final DiaryController diary;
  final VoidCallback onClose;
  final GestureDragStartCallback? onDragStart;

  @override
  State<DiaryPanel> createState() => _DiaryPanelState();
}

class _DiaryPanelState extends State<DiaryPanel> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    widget.diary.add(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final diary = widget.diary;
    final entries = diary.todayEntries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PanelHeader(title: 'Diário do dia', onClose: widget.onClose, onDragStart: widget.onDragStart),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: BuddyTextField(controller: _input, hint: 'O que você fez agora?', onSubmitted: (_) => _add()),
              ),
              const SizedBox(width: 6),
              FillButton(label: 'Anotar', onTap: _add),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: entries.isEmpty
              ? const EmptyMessage('Nada registrado hoje. Anote o que for fazendo — depois é só copiar o relatório. 📝')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.time,
                            style: AppText.display(11.5, weight: FontWeight.w700, color: AppColors.clayDark),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(e.text, style: AppText.body(12.5, height: 1.35))),
                          IconTap(icon: Icons.close, tooltip: 'Remover', onTap: () => diary.remove(e), size: 15),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: Row(
            children: [
              FillButton(label: diary.reportCopied ? 'Copiado ✓' : 'Copiar relatório', onTap: diary.copyReport),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${entries.length} registro(s) hoje', style: AppText.body(11, color: AppColors.inkSoft)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
