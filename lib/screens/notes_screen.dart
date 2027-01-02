import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../models/note.dart';
import '../services/app_scope.dart';
import '../theme.dart';
import '../utils/text.dart';
import '../widgets/common.dart';
import '../widgets/editor_scaffold.dart';

Future<void> openNote(BuildContext context, {Note? note}) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => NoteEditor(note: note)),
);

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.notes});

  final Stream<List<Note>> notes;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Notlar'.tr)),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'note',
      onPressed: () => openNote(context),
      icon: const Icon(Icons.add),
      label: Text('Not al'.tr),
    ),
    body: LiveList(
      stream: widget.notes,
      builder: (context, notes) {
        if (notes.isEmpty) {
          return EmptyState(
            icon: Icons.sticky_note_2_outlined,
            title: 'Aklında kalmasın'.tr,
            message:
                'Alışveriş listesi, bir fikir, unutmaman gereken bir şey: buraya yaz.'
                    .tr,
          );
        }
        final shown = notes
            .where((n) => matches(_query, [n.title, n.content]))
            .toList();
        return Column(
          children: [
            SearchField(
              hint: 'Notlarında ara'.tr,
              onChanged: (q) => setState(() => _query = q),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off,
                      title: 'Böyle bir not yok'.tr,
                      message: 'Başka bir kelimeyle ara.'.tr,
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      // İki sütun; her not kendi yazısı kadar yer kaplar.
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final column in [0, 1]) ...[
                            if (column == 1) const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                children: [
                                  for (var i = column; i < shown.length; i += 2)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _NoteCard(note: shown[i]),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: AppColors.note(context, note.color),
      child: InkWell(
        onTap: () => openNote(context, note: note),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.title.isNotEmpty)
                Text(
                  note.title,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (note.title.isNotEmpty && note.content.isNotEmpty)
                const SizedBox(height: 6),
              if (note.content.isNotEmpty)
                Text(
                  note.content,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(height: 1.4),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  static const _colorNames = ['Sade', 'Mercan', 'Sarı', 'Yeşil', 'Mavi', 'Mor'];

  late final _title = TextEditingController(text: widget.note?.title);
  late final _content = TextEditingController(text: widget.note?.content);
  late int _color = widget.note?.color ?? 0;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    final repository = AppScope.of(context).notes;
    final theme = Theme.of(context);
    const plain = InputDecoration(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    );
    return EditorScaffold(
      title: note == null ? 'Yeni not'.tr : 'Not'.tr,
      background: AppColors.note(context, _color),
      isDirty: () =>
          _title.text != (note?.title ?? '') ||
          _content.text != (note?.content ?? '') ||
          _color != (note?.color ?? 0),
      validate: () => _title.text.trim().isEmpty && _content.text.trim().isEmpty
          ? 'Kaydetmek için bir şeyler yaz'.tr
          : null,
      onSave: () => repository.save(
        Note(
          id: note?.id ?? '',
          title: _title.text.trim(),
          content: _content.text.trim(),
          color: _color,
        ),
      ),
      deleteTitle: 'Bu not silinsin mi?'.tr,
      onDelete: note == null ? null : () => repository.delete(note.id),
      children: [
        Row(
          children: [
            for (var i = 0; i < _colorNames.length; i++)
              Semantics(
                selected: i == _color,
                child: IconButton(
                  onPressed: () => setState(() => _color = i),
                  tooltip: _colorNames[i].tr,
                  icon: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.note(context, i),
                      border: Border.all(
                        width: i == _color ? 2.5 : 1,
                        color: i == _color
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          style: theme.textTheme.headlineSmall,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: plain.copyWith(hintText: 'Başlık'.tr),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _content,
          minLines: 10,
          maxLines: null,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          textCapitalization: TextCapitalization.sentences,
          decoration: plain.copyWith(hintText: 'Notunu yaz'.tr),
        ),
      ],
    );
  }
}
