import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../models/memory.dart';
import '../services/app_scope.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'memories_screen.dart';

/// Geçmiş aylara gidilebilen ruh hali takvimi.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.now});

  /// Testlerde sabit bir gün vermek için.
  final DateTime? now;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final _memories = AppScope.of(context).memories.watchAll();
  late final DateTime _today = dayOf(widget.now ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);

  bool get _isLast =>
      _month.year == _today.year && _month.month == _today.month;

  void _move(int by) {
    if (by > 0 && _isLast) return;
    setState(() => _month = DateTime(_month.year, _month.month + by));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Takvim'.tr)),
      body: StreamBuilder<List<Memory>>(
        stream: _memories,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Takvim açılamadı'.tr,
              message: 'İnternet bağlantını kontrol edip tekrar dene.'.tr,
            );
          }
          final month = (snapshot.data ?? const <Memory>[])
              .where(
                (m) =>
                    m.day?.year == _month.year && m.day?.month == _month.month,
              )
              .toList();
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (d) {
              final speed = d.primaryVelocity ?? 0;
              if (speed.abs() > 200) _move(speed > 0 ? -1 : 1);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _move(-1),
                      tooltip: 'Önceki ay'.tr,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        monthAndYear(_month),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: _isLast ? null : () => _move(1),
                      tooltip: 'Sonraki ay'.tr,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _MonthGrid(month: _month, today: _today, memories: month),
                const SizedBox(height: 20),
                _Summary(memories: month, loaded: snapshot.hasData),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.memories,
  });

  final DateTime month;
  final DateTime today;
  final List<Memory> memories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blanks = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      children: [
        Row(
          children: [
            for (final name in shortWeekdays)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (var start = 1 - blanks; start <= days; start += 7)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                for (var d = start; d < start + 7; d++)
                  Expanded(
                    child: d < 1 || d > days
                        ? const SizedBox.shrink()
                        : DayMood(
                            day: DateTime(month.year, month.month, d),
                            today: today,
                            memories: memories,
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ayın ruh hali dökümü.
class _Summary extends StatelessWidget {
  const _Summary({required this.memories, required this.loaded});

  final List<Memory> memories;
  final bool loaded;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (!loaded) return const SizedBox.shrink();
    if (memories.isEmpty) {
      return Text('Bu ay anı yok. Bir güne dokunup yazabilirsin.'.tr);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bu ay {n} anı'.trWith({'n': memories.length}),
          style: text.titleLarge,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final mood in Mood.values)
              Expanded(
                child: Semantics(
                  label:
                      '${mood.label}: ${memories.where((m) => m.mood == mood).length}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(mood.emoji, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 4),
                      Text(
                        '${memories.where((m) => m.mood == mood).length}',
                        style: text.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Bir günün ruh hali. Dokununca o günün anısı açılır, yoksa yenisi yazılır.
class DayMood extends StatelessWidget {
  const DayMood({
    super.key,
    required this.day,
    required this.today,
    required this.memories,
  });

  final DateTime day;
  final DateTime today;
  final List<Memory> memories;

  Future<void> _open(BuildContext context, List<Memory> ofDay) async {
    if (ofDay.length < 2) {
      openMemory(context, memory: ofDay.firstOrNull, date: day);
      return;
    }
    final chosen = await showModalBottomSheet<Memory>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final m in ofDay)
              ListTile(
                leading: m.mood == null
                    ? const Icon(Icons.auto_stories_outlined)
                    : Text(m.mood!.emoji, style: const TextStyle(fontSize: 24)),
                title: Text(m.title),
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && context.mounted) openMemory(context, memory: chosen);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ofDay = memories.where((m) => m.day == day).toList();
    final mood = ofDay.map((m) => m.mood).nonNulls.firstOrNull;
    final isFuture = day.isAfter(today);
    final isToday = day == dayOf(today);
    return Semantics(
      label:
          '${longDate(day)}, ${weekday(day)}: ${ofDay.isEmpty ? 'anı yok'.tr : mood?.label ?? 'anı var'.tr}',
      excludeSemantics: true,
      button: !isFuture,
      child: InkWell(
        onTap: isFuture ? null : () => _open(context, ofDay),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ofDay.isEmpty ? null : scheme.surfaceContainerLowest,
                border: isFuture
                    ? null
                    : Border.all(
                        color: isToday
                            ? scheme.secondary
                            : scheme.outlineVariant,
                        width: isToday ? 2 : 1,
                      ),
              ),
              child: ofDay.isEmpty
                  ? null
                  : mood == null
                  ? const Icon(Icons.auto_stories_outlined, size: 18)
                  : Text(mood.emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 4),
            Text(
              '${day.day}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isFuture
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.5)
                    : null,
                fontWeight: isToday ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
