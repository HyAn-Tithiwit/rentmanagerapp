import '../db/app_db.dart';

class AnnouncementRepo {
  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await AppDb.instance();
    return db.query(
      "announcements",
      orderBy: "created_at DESC",
    );
  }

  Future<void> create({
    required String title,
    required String content,
  }) async {
    final db = await AppDb.instance();
    await db.insert("announcements", {
      "title": title.trim(),
      "content": content.trim(),
      "created_at": DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> delete(int id) async {
    final db = await AppDb.instance();
    await db.delete("announcements", where: "id = ?", whereArgs: [id]);
  }
}
