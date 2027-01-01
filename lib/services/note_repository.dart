import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';
import 'repository.dart';

/// Notlar telefonda saklanır; her not onu yazan hesaba aittir.
class NoteRepository implements Repository<Note> {
  NoteRepository(this.currentUid);

  final String Function() currentUid;
  final _changes = StreamController<void>.broadcast();
  late final Future<Database> _db = _open();

  Future<Database> _open() async => openDatabase(
    join(await getDatabasesPath(), 'event.db'),
    version: 2,
    onCreate: (db, _) => db.execute(
      'CREATE TABLE events(id INTEGER PRIMARY KEY, title TEXT, content TEXT, '
      'owner TEXT, color INTEGER NOT NULL DEFAULT 0)',
    ),
    onUpgrade: (db, oldVersion, _) async {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE events ADD COLUMN owner TEXT');
        await db.execute(
          'ALTER TABLE events ADD COLUMN color INTEGER NOT NULL DEFAULT 0',
        );
      }
    },
  );

  Future<List<Note>> _load(String uid) async {
    final db = await _db;
    // İlk sürümden kalan sahipsiz notlar, güncellemeden sonra ilk giren hesaba geçer.
    await db.update('events', {'owner': uid}, where: 'owner IS NULL');
    final rows = await db.query(
      'events',
      where: 'owner = ?',
      whereArgs: [uid],
      orderBy: 'id DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  @override
  Stream<List<Note>> watchAll() {
    final uid = currentUid();
    late final StreamController<List<Note>> controller;
    StreamSubscription<void>? subscription;
    Future<void> emit() async {
      try {
        final notes = await _load(uid);
        if (!controller.isClosed) controller.add(notes);
      } catch (e, s) {
        if (!controller.isClosed) controller.addError(e, s);
      }
    }

    controller = StreamController(
      onListen: () {
        subscription = _changes.stream.listen((_) => emit());
        emit();
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> save(Note note) async {
    final db = await _db;
    if (note.id.isEmpty) {
      await db.insert('events', {...note.toMap(), 'owner': currentUid()});
    } else {
      await db.update(
        'events',
        note.toMap(),
        where: 'id = ? AND owner = ?',
        whereArgs: [int.parse(note.id), currentUid()],
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete(
      'events',
      where: 'id = ? AND owner = ?',
      whereArgs: [int.parse(id), currentUid()],
    );
    _changes.add(null);
  }
}
