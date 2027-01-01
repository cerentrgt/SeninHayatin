import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'repository.dart';

/// Person/{kullanıcı}/{koleksiyon} altındaki kayıtlar.
class FirestoreRepository<T> implements Repository<T> {
  FirestoreRepository({
    required this.collection,
    required this.fromMap,
    required this.toMap,
    required this.idOf,
    required this.compare,
  });

  final String collection;
  final T Function(String id, Map<String, dynamic> map) fromMap;
  final Map<String, dynamic> Function(T item) toMap;
  final String Function(T item) idOf;
  final int Function(T a, T b) compare;

  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore
      .instance
      .collection('Person')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection(collection);

  @override
  Stream<List<T>> watchAll() => _ref.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((d) => fromMap(d.id, d.data())).toList()
          ..sort(compare),
  );

  @override
  Future<void> save(T item) {
    final id = idOf(item);
    final doc = id.isEmpty ? _ref.doc() : _ref.doc(id);
    return _send(doc.set(toMap(item), SetOptions(merge: true)));
  }

  @override
  Future<void> delete(String id) => _send(_ref.doc(id).delete());

  /// İnternet yokken Firestore kaydı telefonda tutar ve sonra gönderir, ama
  /// sunucu yanıtı gelmeden bitmez. Kullanıcıyı bekletmemek için süre sınırı var.
  Future<void> _send(Future<void> write) =>
      write.timeout(const Duration(seconds: 6), onTimeout: () {});
}
