import '../db/app_db.dart';
import '../models/models.dart';

class BillRepo {
  Future<List<BillModel>> getByTenant(int tenantId) async {
    final db = await AppDb.instance();
    // JOIN contract to filter by tenant_id
    final rows = await db.rawQuery('''
      SELECT b.*
      FROM bills b
      JOIN contracts c ON b.contract_id = c.id
      WHERE c.tenant_id = ?
      ORDER BY b.id DESC
    ''', [tenantId]);

    return rows.map((e) => BillModel(
      id: e["id"] as int,
      contractId: e["contract_id"] as int,
      billMonth: e["bill_month"] as String,
      roomFee: e["room_fee"] as int,
      electric: e["electric"] as int,
      water: e["water"] as int,
      internet: e["internet"] as int,
      other: e["other"] as int,
      total: e["total"] as int,
      isPaid: (e["is_paid"] as int) == 1,
      paidAt: (e["paid_at"] as int?) == null ? null : DateTime.fromMillisecondsSinceEpoch(e["paid_at"] as int),
    )).toList();
  }

  Future<List<BillView>> getAllViews({bool? paid}) async {
    final db = await AppDb.instance();

    final where = (paid == null)
        ? ""
        : (paid ? "WHERE b.is_paid = 1" : "WHERE b.is_paid = 0");

    final rows = await db.rawQuery('''
      SELECT b.id, b.contract_id,
             c.tenant_id, t.full_name AS tenant_name,
             c.room_id, r.name AS room_name,
             b.bill_month, b.room_fee, b.electric, b.water, b.internet, b.other, b.total,
             b.is_paid, b.paid_at
      FROM bills b
      JOIN contracts c ON c.id = b.contract_id
      JOIN tenants t ON t.id = c.tenant_id
      JOIN rooms r ON r.id = c.room_id
      $where
      ORDER BY b.id DESC
    ''');

    return rows.map((e) => BillView(
      id: e["id"] as int,
      contractId: e["contract_id"] as int,
      tenantId: e["tenant_id"] as int,
      tenantName: e["tenant_name"] as String,
      roomId: e["room_id"] as int,
      roomName: e["room_name"] as String,
      billMonth: e["bill_month"] as String,
      roomFee: e["room_fee"] as int,
      electric: e["electric"] as int,
      water: e["water"] as int,
      internet: e["internet"] as int,
      other: e["other"] as int,
      total: e["total"] as int,
      isPaid: (e["is_paid"] as int) == 1,
      paidAt: e["paid_at"] == null ? null : DateTime.fromMillisecondsSinceEpoch(e["paid_at"] as int),
    )).toList();
  }

  int calcTotal({
    required int roomFee,
    required int electric,
    required int water,
    required int internet,
    required int other,
  }) => roomFee + electric + water + internet + other;

  Future<int> createBill({
    required int contractId,
    required String billMonth, // YYYY-MM
    required int roomFee,
    required int electric,
    required int water,
    required int internet,
    required int other,
  }) async {
    final db = await AppDb.instance();
    final now = DateTime.now().millisecondsSinceEpoch;

    final total = calcTotal(
      roomFee: roomFee,
      electric: electric,
      water: water,
      internet: internet,
      other: other,
    );

    // chặn trùng theo (contract_id, bill_month)
    final existed = await db.query(
      "bills",
      columns: ["id"],
      where: "contract_id = ? AND bill_month = ?",
      whereArgs: [contractId, billMonth],
      limit: 1,
    );
    if (existed.isNotEmpty) {
      throw Exception("Hóa đơn tháng này đã tồn tại cho hợp đồng này.");
    }

    return db.insert("bills", {
      "contract_id": contractId,
      "bill_month": billMonth,
      "room_fee": roomFee,
      "electric": electric,
      "water": water,
      "internet": internet,
      "other": other,
      "total": total,
      "is_paid": 0,
      "paid_at": null,
      "created_at": now,
    });
  }

  Future<void> markPaid(int billId) async {
    final db = await AppDb.instance();
    await db.update(
      "bills",
      {
        "is_paid": 1,
        "paid_at": DateTime.now().millisecondsSinceEpoch,
      },
      where: "id = ?",
      whereArgs: [billId],
    );
  }

  Future<void> deleteBill(int id) async {
    final db = await AppDb.instance();
    await db.delete("bills", where: "id = ?", whereArgs: [id]);
  }
}
