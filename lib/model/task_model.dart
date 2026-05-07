class Task {
  final int? id;
  final String judul;
  final String deskripsi;
  final String dueDate;
  final String kategori; // 'penting' atau 'biasa'
  final int isDone;      // 0 = belum, 1 = selesai
  final String createdAt;

  Task({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.dueDate,
    required this.kategori,
    this.isDone = 0,
    required this.createdAt,
  });

  // Convert Task ke Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'due_date': dueDate,
      'kategori': kategori,
      'is_done': isDone,
      'created_at': createdAt,
    };
  }

  // Convert Map dari SQLite ke Task object
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      dueDate: map['due_date'],
      kategori: map['kategori'],
      isDone: map['is_done'],
      createdAt: map['created_at'],
    );
  }

  // Copy dengan perubahan
  Task copyWith({
    int? id,
    String? judul,
    String? deskripsi,
    String? dueDate,
    String? kategori,
    int? isDone,
    String? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      dueDate: dueDate ?? this.dueDate,
      kategori: kategori ?? this.kategori,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}