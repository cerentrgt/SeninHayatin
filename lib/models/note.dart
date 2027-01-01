class Note {
  const Note({
    this.id = '',
    required this.title,
    required this.content,
    this.color = 0,
  });

  final String id;
  final String title;
  final String content;

  /// AppColors.notesLight / notesDark içindeki sıra.
  final int color;

  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: '${map['id']}',
    title: '${map['title'] ?? ''}',
    content: '${map['content'] ?? ''}',
    color: map['color'] as int? ?? 0,
  );

  Map<String, Object?> toMap() => {
    'title': title,
    'content': content,
    'color': color,
  };
}
