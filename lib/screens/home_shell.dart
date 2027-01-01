import 'dart:async';

import 'package:flutter/material.dart';

import '../models/dream.dart';
import '../models/memory.dart';
import '../models/note.dart';
import '../services/app_scope.dart';
import '../services/auth_service.dart';
import '../utils/dates.dart';
import 'dreams_screen.dart';
import 'memories_screen.dart';
import 'notes_screen.dart';
import 'today_screen.dart';

/// Alt menüsü olan ana iskelet. Listeleri bir kez dinler, sekmelere dağıtır.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final AppServices _services = AppScope.of(context);
  // Hem ana sayfa hem kendi sekmesi dinlediği için akışlar ayrı ayrı açılır.
  late final Stream<List<Memory>> _todayMemories = _services.memories
      .watchAll();
  late final Stream<List<Memory>> _memories = _services.memories.watchAll();
  late final Stream<List<Dream>> _todayDreams = _services.dreams.watchAll();
  late final Stream<List<Dream>> _dreams = _services.dreams.watchAll();
  late final Stream<List<Note>> _notes = _services.notes.watchAll();
  int _tab = 0;
  StreamSubscription<List<Memory>>? _reminderUpdates;
  List<Memory>? _latestMemories;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _reminderUpdates = _services.memories.watchAll().listen(
      (memories) {
        _latestMemories = memories;
        _refreshReminder();
      },
      onError: (Object e) => debugPrint('Hatırlatma için anılar okunamadı: $e'),
    );
    // Uygulama arka planda beklerken gün değişmiş olabilir.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        setState(() {});
        _refreshReminder();
      },
    );
  }

  void _refreshReminder() {
    final memories = _latestMemories;
    if (memories == null) return;
    final today = dayOf(DateTime.now());
    _services.reminder.refresh(
      writtenToday: memories.any((m) => m.day == today),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _reminderUpdates?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Geri tuşu önce ana sekmeye döner, oradayken uygulamadan çıkar.
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _tab = 0);
    },
    child: Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          TodayScreen(
            user: widget.user,
            memories: _todayMemories,
            dreams: _todayDreams,
            onOpenDreams: () => setState(() => _tab = 2),
          ),
          MemoriesScreen(memories: _memories),
          DreamsScreen(dreams: _dreams),
          NotesScreen(notes: _notes),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_twilight_outlined),
            selectedIcon: Icon(Icons.wb_twilight),
            label: 'Bugün',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Anılar',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Hayaller',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2),
            label: 'Notlar',
          ),
        ],
      ),
    ),
  );
}
