import 'package:flutter/material.dart';

import '../models/dream.dart';
import '../services/app_scope.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/editor_scaffold.dart';

Future<void> openDream(BuildContext context, {Dream? dream}) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => DreamEditor(dream: dream)),
);

/// Hedef tarihine kalan süreyi anlatır.
String timeLeft(DateTime target, DateTime today) {
  final days = DateTime.utc(
    target.year,
    target.month,
    target.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (days) {
    0 => 'Hedef bugün',
    1 => 'Yarın',
    > 1 && < 60 => '$days gün kaldı',
    >= 60 => '${days ~/ 30} ay kaldı',
    _ => 'Hedef tarihi geçti, yeni bir tarih seçebilirsin',
  };
}

class DreamsScreen extends StatelessWidget {
  const DreamsScreen({super.key, required this.dreams});

  final Stream<List<Dream>> dreams;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hayaller')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'dream',
      onPressed: () => openDream(context),
      icon: const Icon(Icons.add),
      label: const Text('Hayal ekle'),
    ),
    body: LiveList(
      stream: dreams,
      builder: (context, dreams) {
        if (dreams.isEmpty) {
          return const EmptyState(
            icon: Icons.star_outline,
            title: 'Neyi hayal ediyorsun?',
            message:
                'Küçük ya da büyük fark etmez. Yaz, gerçekleşince yıldızını doldur.',
          );
        }
        final done = dreams.where((d) => d.isDone).length;
        final today = DateTime.now();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Text(
              done == 0
                  ? '${dreams.length} hayalin var'
                  : '${dreams.length} hayalinden $done tanesi gerçekleşti',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            for (final dream in dreams)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DreamCard(dream: dream, today: today),
              ),
          ],
        );
      },
    ),
  );
}

class DreamCard extends StatelessWidget {
  const DreamCard({super.key, required this.dream, required this.today});

  final Dream dream;
  final DateTime today;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AppScope.of(
        context,
      ).dreams.save(dream.withDone(dream.isDone ? null : dayOf(today)));
      if (!dream.isDone) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Hayalin gerçek oldu! 🎉')),
        );
      }
    } catch (e) {
      debugPrint('Hayal güncellenemedi: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Kaydedilemedi. Tekrar dene.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = dream.isDone
        ? '${longDate(dream.doneOn!)} tarihinde gerçekleşti'
        : dream.target == null
        ? null
        : timeLeft(dream.target!, today);
    return Card(
      child: InkWell(
        onTap: () => openDream(context, dream: dream),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => _toggle(context),
                tooltip: dream.isDone
                    ? 'Gerçekleşmedi olarak işaretle'
                    : 'Gerçekleşti olarak işaretle',
                icon: Icon(
                  dream.isDone ? Icons.star : Icons.star_outline,
                  size: 28,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dream.text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (detail != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          detail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DreamEditor extends StatefulWidget {
  const DreamEditor({super.key, this.dream});

  final Dream? dream;

  @override
  State<DreamEditor> createState() => _DreamEditorState();
}

class _DreamEditorState extends State<DreamEditor> {
  late final _text = TextEditingController(text: widget.dream?.text);
  late DateTime? _target = widget.dream?.target;
  late DateTime? _doneOn = widget.dream?.doneOn;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dream = widget.dream;
    final repository = AppScope.of(context).dreams;
    final today = dayOf(DateTime.now());
    return EditorScaffold(
      title: dream == null ? 'Yeni hayal' : 'Hayal',
      isDirty: () =>
          _text.text != (dream?.text ?? '') ||
          _target != dream?.target ||
          _doneOn != dream?.doneOn,
      validate: () => _text.text.trim().isEmpty ? 'Hayalini yaz' : null,
      onSave: () => repository.save(
        Dream(
          id: dream?.id ?? '',
          text: _text.text.trim(),
          target: _target,
          doneOn: _doneOn,
        ),
      ),
      deleteTitle: 'Bu hayal silinsin mi?',
      onDelete: dream == null ? null : () => repository.delete(dream.id),
      children: [
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Hayalin ne?',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),
        DateField(
          label: 'Hedef tarihi (isteğe bağlı)',
          text: _target == null ? 'Tarih seç' : longDate(_target!),
          value: _target,
          first: today,
          last: DateTime(today.year + 50),
          onChanged: (d) => setState(() => _target = d),
          onClear: _target == null
              ? null
              : () => setState(() => _target = null),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Gerçekleşti'),
          subtitle: _doneOn == null ? null : Text(longDate(_doneOn!)),
          value: _doneOn != null,
          onChanged: (on) =>
              setState(() => _doneOn = on ? (dream?.doneOn ?? today) : null),
        ),
      ],
    );
  }
}
