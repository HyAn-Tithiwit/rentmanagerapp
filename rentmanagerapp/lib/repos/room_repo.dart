import '../db/app_db.dart';
import '../models/models.dart';

class RoomRepo {
  // ✅ NEW: getById
  Future<RoomModel?> getById(int id) async {
    final db = await AppDb.instance();
    final rows = await db.query(
      "rooms",
      where: "id = ?",
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final e = rows.first;
    return RoomModel(
      id: e["id"] as int,
      areaId: e["area_id"] as int?,
      name: e["name"] as String,
      price: e["price"] as int,
      areaSize: (e["area_size"] as num?)?.toDouble(),
      status: RoomStatusX.fromDb(e["status"] as String),
    );
  }

  Future<List<RoomModel>> getAll({int? areaId, RoomStatus? status}) async {
    final db = await AppDb.instance();
    String? where;
    List<dynamic>? whereArgs;

    if (areaId != null && status != null) {
      where = "area_id = ? AND status = ?";
      whereArgs = [areaId, status.db];
    } else if (areaId != null) {
      where = "area_id = ?";
      whereArgs = [areaId];
    } else if (status != null) {
      where = "status = ?";
      whereArgs = [status.db];
    }

    final rows = await db.query(
      "rooms",
      where: where,
      whereArgs: whereArgs,
      orderBy: "id DESC",
    );
    return rows.map((e) => RoomModel(
      id: e["id"] as int,
      areaId: e["area_id"] as int?,
      name: e["name"] as String,
      price: e["price"] as int,
      areaSize: (e["area_size"] as num?)?.toDouble(),
      status: RoomStatusX.fromDb(e["status"] as String),
    )).toList();
  }

  Future<int> create({
    required int areaId,
    required String name,
    required int price,
    double? areaSize,
    required RoomStatus status,
  }) async {
    final db = await AppDb.instance();
    return await db.insert("rooms", {
      "area_id": areaId,
      "name": name,
      "price": price,
      "area_size": areaSize,
      "status": status.db,
      "created_at": DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> update({
    required int id,
    required int areaId,
    required String name,
    required int price,
    double? areaSize,
    required RoomStatus status,
  }) async {
    final db = await AppDb.instance();
    await db.update(
      "rooms",
      {
        "area_id": areaId,
        "name": name,
        "price": price,
        "area_size": areaSize,
        "status": status.db,
      },
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await AppDb.instance();
    await db.delete("rooms", where: "id = ?", whereArgs: [id]);
  }
}
