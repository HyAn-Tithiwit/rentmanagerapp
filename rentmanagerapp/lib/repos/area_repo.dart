import '../db/app_db.dart';
import '../models/models.dart';

class AreaRepo {
  Future<List<AreaModel>> getAll() async {
    final db = await AppDb.instance();
    final rows = await db.query("areas", orderBy: "id DESC");
    return rows
        .map((e) => AreaModel(
      id: e["id"] as int,
      name: e["name"] as String,
      note: e["note"] as String?,
    ))
        .toList();
  }

  Future<int> create({required String name, String? note}) async {
    final db = await AppDb.instance();
    return db.insert("areas", {
      "name": name.trim(),
      "note": note?.trim(),
      "created_at": DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> update({required int id, required String name, String? note}) async {
    final db = await AppDb.instance();
    await db.update(
      "areas",
      {"name": name.trim(), "note": note?.trim()},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await AppDb.instance();
    await db.delete("areas", where: "id = ?", whereArgs: [id]);
  }
}
