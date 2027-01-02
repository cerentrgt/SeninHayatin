import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../models/memory.dart';
import '../services/app_scope.dart';
import '../utils/dates.dart';
import '../utils/text.dart';
import '../widgets/common.dart';
import '../widgets/editor_scaffold.dart';

Future<void> openMemory(
  BuildContext context, {
  Memory? memory,
  Mood? mood,
  DateTime? date,
}) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (_) => MemoryEditor(memory: memory, mood: mood, date: date),
  ),
);

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key, required this.memories});

  final Stream<List<Memory>> memories;

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Anılar'.tr)),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'memory',
      onPressed: () => openMemory(context),
      icon: const Icon(Icons.edit_outlined),
      label: Text('Anı yaz'.tr),
    ),
    body: LiveList(
      stream: widget.memories,
      builder: (context, memories) {
        if (memories.isEmpty) {
          return EmptyState(
            icon: Icons.auto_stories_outlined,
            title: 'İlk sayfa seni bekliyor'.tr,
            message: 'Bugün aklında kalan küçük bir şeyi yazarak başla.'.tr,
          );
        }
        final shown = memories
            .where((m) => matches(_query, [m.title, m.text, m.date]))
            .toList();
        return Column(
          children: [
            SearchField(
              hint: 'Anılarında ara'.tr,
              onChanged: (q) => setState(() => _query = q),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off,
                      title: 'Böyle bir anı yok'.tr,
                      message: 'Başka bir kelimeyle ara.'.tr,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => MemoryCard(memory: shown[i]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class MemoryCard extends StatelessWidget {
  const MemoryCard({super.key, required this.memory});

  final Memory memory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = memory.day;
    return Card(
      child: InkWell(
        onTap: () => openMemory(context, memory: memory),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day == null ? memory.date : longDate(day),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(memory.title, style: theme.textTheme.titleLarge),
                    if (memory.text.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        memory.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (memory.mood != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    memory.mood!.emoji,
                    semanticsLabel: memory.mood!.label,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MoodButton extends StatelessWidget {
  const MoodButton({
    super.key,
    required this.mood,
    required this.onTap,
    this.selected = false,
  });

  final Mood mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? theme.colorScheme.secondary.withValues(alpha: 0.16)
                : null,
            border: Border.all(
              color: selected
                  ? theme.colorScheme.secondary
                  : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              ExcludeSemantics(
                child: Text(mood.emoji, style: const TextStyle(fontSize: 32)),
              ),
              const SizedBox(height: 4),
              Text(mood.label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class MemoryEditor extends StatefulWidget {
  const MemoryEditor({super.key, this.memory, this.mood, this.date});

  final Memory? memory;
  final Mood? mood;

  /// Yeni anının günü; verilmezse bugün.
  final DateTime? date;

  @override
  State<MemoryEditor> createState() => _MemoryEditorState();
}

class _MemoryEditorState extends State<MemoryEditor> {
  late final _title = TextEditingController(text: widget.memory?.title);
  late final _text = TextEditingController(text: widget.memory?.text);
  late final String _startDate =
      widget.memory?.date ?? formatDate(widget.date ?? DateTime.now());
  late String _date = _startDate;
  late Mood? _mood = widget.memory?.mood ?? widget.mood;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memory = widget.memory;
    final repository = AppScope.of(context).memories;
    final day = parseDate(_date);
    return EditorScaffold(
      title: memory == null ? 'Yeni anı'.tr : 'Anı'.tr,
      isDirty: () =>
          _title.text != (memory?.title ?? '') ||
          _text.text != (memory?.text ?? '') ||
          _date != _startDate ||
          _mood != (memory?.mood ?? widget.mood),
      validate: () =>
          _title.text.trim().isEmpty ? 'Anına bir başlık ver'.tr : null,
      onSave: () => repository.save(
        Memory(
          id: memory?.id ?? '',
          title: _title.text.trim(),
          text: _text.text.trim(),
          date: _date,
          mood: _mood,
        ),
      ),
      deleteTitle: 'Bu anı silinsin mi?'.tr,
      onDelete: memory == null ? null : () => repository.delete(memory.id),
      children: [
        Row(
          children: [
            for (final mood in Mood.values)
              Expanded(
                child: MoodButton(
                  mood: mood,
                  selected: mood == _mood,
                  // Seçili olana tekrar dokunmak seçimi kaldırır.
                  onTap: () =>
                      setState(() => _mood = mood == _mood ? null : mood),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        DateField(
          label: 'Tarih'.tr,
          text: day == null ? _date : '${longDate(day)}, ${weekday(day)}',
          value: day,
          first: DateTime(1940),
          last: DateTime.now(),
          onChanged: (d) => setState(() => _date = formatDate(d)),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: 'Başlık'.tr),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _text,
          minLines: 8,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'Neler oldu?'.tr,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
