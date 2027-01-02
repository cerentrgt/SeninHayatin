import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/language.dart';
import '../models/dream.dart';
import '../models/memory.dart';
import '../services/app_scope.dart';
import '../services/auth_service.dart';
import '../services/weather_service.dart';
import '../utils/dates.dart';
import '../utils/quotes.dart';
import '../widgets/common.dart';
import '../widgets/sky.dart';
import 'calendar_screen.dart';
import 'dreams_screen.dart';
import 'memories_screen.dart';
import 'profile_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.user,
    required this.memories,
    required this.dreams,
    required this.onOpenDreams,
    this.now,
  });

  final AppUser user;
  final Stream<List<Memory>> memories;
  final Stream<List<Dream>> dreams;
  final VoidCallback onOpenDreams;

  /// Testlerde sabit bir saat vermek için.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final time = now ?? DateTime.now();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(user: user, time: time),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  quoteOf(time),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                StreamBuilder<List<Memory>>(
                  stream: memories,
                  builder: (context, snapshot) =>
                      _Mood(memories: snapshot.data ?? const [], today: time),
                ),
                StreamBuilder<List<Dream>>(
                  stream: dreams,
                  builder: (context, snapshot) => _NextDream(
                    dream: snapshot.data?.where((d) => !d.isDone).firstOrNull,
                    loaded: snapshot.hasData,
                    today: time,
                    onOpenDreams: onOpenDreams,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user, required this.time});

  final AppUser user;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final greeting = DayPart.of(time).greeting;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Sky(
        time: time,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 130),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.firstName.isEmpty
                            ? greeting
                            : '$greeting,\n${user.firstName}',
                        style: text.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${longDate(time)}, ${weekday(time)}',
                        style: text.bodyLarge?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const _WeatherLine(),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(),
                    ),
                  ),
                  tooltip: 'Profil'.tr,
                  icon: UserAvatar(user: user, radius: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Konum izni daha önce verildiyse havayı gösterir; verilmediyse yalnızca
/// dokununca izin ister.
class _WeatherLine extends StatefulWidget {
  const _WeatherLine();

  @override
  State<_WeatherLine> createState() => _WeatherLineState();
}

class _WeatherLineState extends State<_WeatherLine> {
  Weather? _weather;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load(byUser: false);
  }

  Future<void> _load({required bool byUser}) async {
    final service = AppScope.of(context).weather;
    if (byUser) setState(() => _busy = true);
    Weather? weather;
    String? problem;
    try {
      weather = await service.load(askPermission: byUser);
    } on WeatherFailure catch (e) {
      problem = e.message;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _weather = weather ?? _weather;
    });
    if (byUser && problem != null) showMessage(context, problem);
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    return TextButton.icon(
      onPressed: _busy ? null : () => _load(byUser: true),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white,
        padding: EdgeInsets.zero,
      ),
      icon: Icon(weather?.icon ?? Icons.cloud_outlined, size: 20),
      label: Text(
        _busy
            ? 'Hava durumuna bakılıyor…'.tr
            : weather == null
            ? 'Hava durumunu göster'.tr
            : '${weather.temperature}°, ${weather.label.toLowerCase()}',
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// Bugünün ruh hali, son yedi gün ve geçmiş yıllarda bugün.
class _Mood extends StatelessWidget {
  const _Mood({required this.memories, required this.today});

  final List<Memory> memories;
  final DateTime today;

  Memory? _on(DateTime day) {
    final sameDay = memories.where((m) => m.day == day);
    return sameDay.where((m) => m.mood != null).firstOrNull ??
        sameDay.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = dayOf(today);
    final written = _on(day);
    final past = onThisDay(memories, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (written == null) ...[
          _SectionTitle('Bugün nasıldı?'.tr),
          Row(
            children: [
              for (final mood in Mood.values)
                Expanded(
                  child: MoodButton(
                    mood: mood,
                    onTap: () => openMemory(context, mood: mood),
                  ),
                ),
            ],
          ),
        ] else ...[
          _SectionTitle('Bugünün anısı'.tr),
          MemoryCard(memory: written),
        ],
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text('Son yedi gün'.tr, style: theme.textTheme.titleLarge),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const CalendarScreen()),
              ),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text('Takvim'.tr),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 6; i >= 0; i--)
              Expanded(
                child: DayMood(
                  day: DateTime(day.year, day.month, day.day - i),
                  today: day,
                  memories: memories,
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        if (past.isNotEmpty) ...[
          _SectionTitle(
            past.first.day!.year == today.year - 1
                ? 'Geçen yıl bugün'.tr
                : '{n} yıl önce bugün'.trWith({
                    'n': today.year - past.first.day!.year,
                  }),
          ),
          MemoryCard(memory: past.first),
          const SizedBox(height: 28),
        ] else if (memories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Text(
              'Bir ruh hali seçip ilk anını yaz. Seneye bugün burada karşına çıkacak.'
                  .tr,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _NextDream extends StatelessWidget {
  const _NextDream({
    required this.dream,
    required this.loaded,
    required this.today,
    required this.onOpenDreams,
  });

  final Dream? dream;
  final bool loaded;
  final DateTime today;
  final VoidCallback onOpenDreams;

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const SizedBox.shrink();
    final dream = this.dream;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          dream == null ? 'Yeni bir hayal'.tr : 'Sıradaki hayalin'.tr,
        ),
        if (dream == null)
          OutlinedButton(
            onPressed: () => openDream(context),
            child: Text('Hayal ekle'.tr),
          )
        else ...[
          DreamCard(dream: dream, today: today),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onOpenDreams,
              child: Text('Bütün hayallerim'.tr),
            ),
          ),
        ],
      ],
    );
  }
}
