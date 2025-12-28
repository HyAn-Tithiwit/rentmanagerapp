import 'dart:async';
import '../db/app_db.dart';

class Announcement {
  final int id;
  final String title;
  final String content;
  final DateTime createdAt;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });
}

class NotificationRepo {
  static final StreamController<void> _changes =
  StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  void _emit() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<List<Announcement>> getAll() async {
    final db = await AppDb.instance();
    final rows = await db.query(
      "announcements",
      orderBy: "created_at DESC",
    );

    return rows.map((e) {
      return Announcement(
        id: e["id"] as int,
        title: (e["title"] as String?) ?? "",
        content: (e["content"] as String?) ?? "",
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (e["created_at"] as int?) ?? 0,
        ),
      );
    }).toList();
  }

  Future<int> create({
    required String title,
    required String content,
  }) async {
    final db = await AppDb.instance();
    final id = await db.insert("announcements", {
      "title": title.trim(),
      "content": content.trim(),
      "created_at": DateTime.now().millisecondsSinceEpoch,
    });

    _emit();
    return id;
  }

  Future<void> delete(int id) async {
    final db = await AppDb.instance();
    await db.delete("announcements", where: "id = ?", whereArgs: [id]);
    _emit();
  }

  static void disposeStream() {
    _changes.close();
  }
}
