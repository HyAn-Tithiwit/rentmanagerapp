import '../db/app_db.dart';
import '../models/models.dart';

class TenantRepo {
  Future<List<TenantModel>> getAll() async {
    final db = await AppDb.instance();
    final rows = await db.query("tenants", orderBy: "id DESC");
    return rows
        .map((e) => TenantModel(
      id: e["id"] as int,
      userId: e["user_id"] as int?,
      fullName: e["full_name"] as String,
      cccd: e["cccd"] as String?,
      phone: e["phone"] as String?,
      note: e["note"] as String?,
    ))
        .toList();
  }

  Future<TenantModel?> getByUserId(int userId) async {
    final db = await AppDb.instance();
    final rows = await db.query(
      "tenants",
      where: "user_id = ?",
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final r = rows.first;
    return TenantModel(
      id: r["id"] as int,
      userId: r["user_id"] as int?,
      fullName: r["full_name"] as String,
      cccd: r["cccd"] as String?,
      phone: r["phone"] as String?,
      note: r["note"] as String?,
    );
  }

  Future<int> create({
    int? userId,
    required String fullName,
    String? cccd,
    String? phone,
    String? note,
  }) async {
    final db = await AppDb.instance();
    return db.insert("tenants", {
      "user_id": userId,
      "full_name": fullName.trim(),
      "cccd": cccd?.trim(),
      "phone": phone?.trim(),
      "note": note?.trim(),
      "created_at": DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> update({
    required int id,
    int? userId,
    required String fullName,
    String? cccd,
    String? phone,
    String? note,
  }) async {
    final db = await AppDb.instance();
    await db.update(
      "tenants",
      {
        "user_id": userId,
        "full_name": fullName.trim(),
        "cccd": cccd?.trim(),
        "phone": phone?.trim(),
        "note": note?.trim(),
      },
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await AppDb.instance();
    await db.delete("tenants", where: "id = ?", whereArgs: [id]);
  }
}
