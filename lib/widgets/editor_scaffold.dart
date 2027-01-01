import 'package:flutter/material.dart';

import 'common.dart';

/// Anı, hayal ve not düzenleme ekranlarının ortak iskeleti: kaydeder, siler ve
/// kaydedilmemiş yazı varken yanlışlıkla çıkmayı önler.
class EditorScaffold extends StatefulWidget {
  const EditorScaffold({
    super.key,
    required this.title,
    required this.isDirty,
    required this.validate,
    required this.onSave,
    this.onDelete,
    this.deleteTitle = '',
    this.background,
    required this.children,
  });

  final String title;
  final bool Function() isDirty;

  /// Eksik bir alan varsa kullanıcıya gösterilecek metni döner.
  final String? Function() validate;
  final Future<void> Function() onSave;
  final Future<void> Function()? onDelete;
  final String deleteTitle;
  final Color? background;
  final List<Widget> children;

  @override
  State<EditorScaffold> createState() => _EditorScaffoldState();
}

class _EditorScaffoldState extends State<EditorScaffold> {
  bool _busy = false;
  String? _problem;

  Future<void> _run(Future<void> Function() action, String failure) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('$failure $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = failure;
      });
    }
  }

  Future<void> _save() async {
    final problem = widget.validate();
    if (problem != null) return setState(() => _problem = problem);
    await _run(
      widget.onSave,
      'Kaydedilemedi. Yazdıkların burada, tekrar dene.',
    );
  }

  Future<void> _delete() async {
    final yes = await confirm(
      context,
      title: widget.deleteTitle,
      message: 'Sildikten sonra geri alamazsın.',
      action: 'Sil',
    );
    if (yes) await _run(widget.onDelete!, 'Silinemedi. Tekrar dene.');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop || _busy) return;
      final leave =
          !widget.isDirty() ||
          await confirm(
            context,
            title: 'Kaydetmeden çıkılsın mı?',
            message: 'Yazdıkların kaybolur.',
            action: 'Çık',
            cancel: 'Yazmaya devam et',
          );
      if (leave && context.mounted) Navigator.pop(context);
    },
    child: Scaffold(
      backgroundColor: widget.background,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: widget.background,
        actions: [
          if (widget.onDelete != null)
            IconButton(
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Sil',
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: widget.children,
              ),
            ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _problem!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? 'Kaydediliyor…' : 'Kaydet'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Dokununca takvim açan tarih satırı.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.text,
    required this.value,
    required this.first,
    required this.last,
    required this.onChanged,
    this.onClear,
  });

  final String label;
  final String text;
  final DateTime? value;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback? onClear;

  Future<void> _pick(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    var initial = value ?? now;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    borderRadius: BorderRadius.circular(14),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today_outlined),
        suffixIcon: onClear == null
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close),
                tooltip: 'Tarihi kaldır',
              ),
      ),
      child: Text(text),
    ),
  );
}
