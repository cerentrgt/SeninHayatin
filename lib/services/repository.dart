/// Anı, hayal ve notların ortak saklama arayüzü.
abstract class Repository<T> {
  /// Oturumu açık kullanıcının kayıtlarını canlı olarak verir.
  Stream<List<T>> watchAll();

  /// Kimliği boş olan kaydı ekler, diğerlerini günceller.
  Future<void> save(T item);

  Future<void> delete(String id);
}
