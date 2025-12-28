import '../db/app_db.dart';
import '../models/models.dart';

class ContractRepo {
  // ================= USER: lấy hợp đồng đang hiệu lực =================
  Future<ContractView?> getActiveByTenant(int tenantId) async {
    final db = await AppDb.instance();
    final rows = await db.rawQuery('''
      SELECT
        c.id            AS contract_id,
        c.tenant_id     AS tenant_id,
        t.full_name     AS tenant_name,
        c.room_id       AS room_id,
        r.name          AS room_name,
        r.price         AS room_price,        -- debug/đối chiếu
        c.start_at      AS start_at,
        c.end_at        AS end_at,
        c.deposit       AS deposit,
        c.rent_price    AS rent_price,        -- ✅ GIÁ CHỐT HỢP ĐỒNG
        c.is_active     AS is_active
      FROM contracts c
      JOIN tenants t ON t.id = c.tenant_id
      JOIN rooms r   ON r.id = c.room_id
      WHERE c.tenant_id = ? AND c.is_active = 1
      ORDER BY c.id DESC
      LIMIT 1
    ''', [tenantId]);

    if (rows.isEmpty) return null;

    final e = rows.first;

    final int roomPrice = (e["room_price"] as int?) ?? 0;
    final int rentPriceRaw = (e["rent_price"] as int?) ?? 0;
    final int rentPrice = rentPriceRaw > 0 ? rentPriceRaw : roomPrice;

    return ContractView(
      id: e["contract_id"] as int,
      tenantId: e["tenant_id"] as int,
      tenantName: (e["tenant_name"] as String?) ?? "",
      roomId: e["room_id"] as int,
      roomName: (e["room_name"] as String?) ?? "",
      startAt: DateTime.fromMillisecondsSinceEpoch(e["start_at"] as int),
      endAt: e["end_at"] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(e["end_at"] as int),
      deposit: (e["deposit"] as int?) ?? 0,
      rentPrice: rentPrice, // ✅ luôn đúng theo hợp đồng (fallback phòng nếu bị 0/null)
      isActive: (e["is_active"] as int? ?? 0) == 1,
    );
  }

  // ================= ADMIN: danh sách hợp đồng =================
  Future<List<ContractView>> getAllViews() async {
    final db = await AppDb.instance();
    final rows = await db.rawQuery('''
      SELECT
        c.id            AS contract_id,
        c.tenant_id     AS tenant_id,
        t.full_name     AS tenant_name,
        c.room_id       AS room_id,
        r.name          AS room_name,
        r.price         AS room_price,        -- debug/đối chiếu
        c.start_at      AS start_at,
        c.end_at        AS end_at,
        c.deposit       AS deposit,
        c.rent_price    AS rent_price,        -- ✅ GIÁ CHỐT HỢP ĐỒNG
        c.is_active     AS is_active
      FROM contracts c
      JOIN tenants t ON t.id = c.tenant_id
      JOIN rooms r   ON r.id = c.room_id
      ORDER BY c.id DESC
    ''');

    return rows.map((e) {
      final int roomPrice = (e["room_price"] as int?) ?? 0;
      final int rentPriceRaw = (e["rent_price"] as int?) ?? 0;
      final int rentPrice = rentPriceRaw > 0 ? rentPriceRaw : roomPrice;

      return ContractView(
        id: e["contract_id"] as int,
        tenantId: e["tenant_id"] as int,
        tenantName: (e["tenant_name"] as String?) ?? "",
        roomId: e["room_id"] as int,
        roomName: (e["room_name"] as String?) ?? "",
        startAt: DateTime.fromMillisecondsSinceEpoch(e["start_at"] as int),
        endAt: e["end_at"] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(e["end_at"] as int),
        deposit: (e["deposit"] as int?) ?? 0,
        rentPrice: rentPrice, // ✅ chuẩn
        isActive: (e["is_active"] as int? ?? 0) == 1,
      );
    }).toList();
  }

  // ================= CREATE CONTRACT (ADMIN) =================
  Future<int> createContract({
    required int tenantId,
    required int roomId,
    required int deposit,
    required int rentPrice,
    required DateTime startAt,
    DateTime? endAt,
  }) async {
    final db = await AppDb.instance();
    final now = DateTime.now().millisecondsSinceEpoch;

    // chặn phòng có hợp đồng active
    final exist = await db.query(
      "contracts",
      columns: ["id"],
      where: "room_id = ? AND is_active = 1",
      whereArgs: [roomId],
      limit: 1,
    );
    if (exist.isNotEmpty) {
      throw Exception("Phòng này đang có hợp đồng hiệu lực.");
    }

    // ✅ nếu rentPrice bị 0/sai -> tự lấy giá phòng
    int finalRentPrice = rentPrice;
    if (finalRentPrice <= 0) {
      final roomRows = await db.query(
        "rooms",
        columns: ["price"],
        where: "id = ?",
        whereArgs: [roomId],
        limit: 1,
      );
      final roomPrice = roomRows.isNotEmpty ? (roomRows.first["price"] as int? ?? 0) : 0;
      finalRentPrice = roomPrice;
    }

    return await db.transaction((txn) async {
      final id = await txn.insert("contracts", {
        "tenant_id": tenantId,
        "room_id": roomId,
        "start_at": startAt.millisecondsSinceEpoch,
        "end_at": endAt?.millisecondsSinceEpoch,
        "deposit": deposit,
        "rent_price": finalRentPrice, // ✅ giá chốt
        "is_active": 1,
        "created_at": now,
      });

      // set phòng RENTED
      await txn.update(
        "rooms",
        {"status": "RENTED"},
        where: "id = ?",
        whereArgs: [roomId],
      );

      return id;
    });
  }

  // ================= UPDATE CONTRACT =================
  Future<void> updateContract({
    required int contractId,
    required int rentPrice,
    required int deposit,
    required DateTime startAt,
    DateTime? endAt,
  }) async {
    final db = await AppDb.instance();

    // ✅ tránh update về 0 (nếu người dùng xóa input)
    final safeRent = rentPrice <= 0 ? 0 : rentPrice;

    await db.update(
      "contracts",
      {
        "rent_price": safeRent,
        "deposit": deposit,
        "start_at": startAt.millisecondsSinceEpoch,
        "end_at": endAt?.millisecondsSinceEpoch,
      },
      where: "id = ?",
      whereArgs: [contractId],
    );
  }

  // ================= END CONTRACT =================
  Future<void> endContract({
    required int contractId,
    required int roomId,
    required int tenantId,
    bool revokeUser = true,
  }) async {
    final db = await AppDb.instance();
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await txn.update(
        "contracts",
        {
          "is_active": 0,
          "end_at": now,
        },
        where: "id = ?",
        whereArgs: [contractId],
      );

      await txn.update(
        "rooms",
        {"status": "EMPTY"},
        where: "id = ?",
        whereArgs: [roomId],
      );

      if (revokeUser) {
        await txn.update(
          "tenants",
          {"user_id": null},
          where: "id = ?",
          whereArgs: [tenantId],
        );
      }
    });
  }

  // ================= HARD DELETE =================
  Future<void> deleteContractHard(int id) async {
    final db = await AppDb.instance();
    await db.delete("contracts", where: "id = ?", whereArgs: [id]);
  }
}
