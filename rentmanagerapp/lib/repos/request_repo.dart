import 'dart:async';

import '../db/app_db.dart';
import '../models/models.dart';

class RequestRepo {
  // Stream báo thay đổi (create/update) để UI refresh
  static final StreamController<void> _changes =
  StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  void _emit() {
    if (!_changes.isClosed) _changes.add(null);
  }

  // ================= CREATE REQUEST (USER) =================
  Future<int> create({
    required int tenantId,
    required String title,
    required String detail,
  }) async {
    final db = await AppDb.instance();

    final id = await db.insert("requests", {
      "tenant_id": tenantId,
      "title": title.trim(),
      "detail": detail.trim(),
      "status": RequestStatus.OPEN.db, // OPEN/DOING/DONE
      "created_at": DateTime.now().millisecondsSinceEpoch,
      "updated_at": DateTime.now().millisecondsSinceEpoch,
    });

    _emit();
    return id;
  }

  // ================= GET REQUESTS BY TENANT (USER) =================
  Future<List<RepairRequestModel>> getByTenant(int tenantId) async {
    final db = await AppDb.instance();
    final rows = await db.query(
      "requests",
      where: "tenant_id = ?",
      whereArgs: [tenantId],
      orderBy: "created_at DESC",
    );

    return rows.map((e) {
      return RepairRequestModel(
        id: e["id"] as int,
        tenantId: e["tenant_id"] as int,
        title: (e["title"] as String?) ?? "",
        detail: (e["detail"] as String?) ?? "",
        status: RequestStatusX.fromDb(e["status"] as String?),
        adminNote: null, // ✅ không dùng nữa
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (e["created_at"] as int?) ?? 0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
            (e["updated_at"] as int?) ?? 0),
      );
    }).toList();
  }

  // ================= GET ALL REQUESTS (ADMIN) =================
  Future<List<RepairRequestModel>> getAll() async {
    final db = await AppDb.instance();
    final rows = await db.rawQuery('''
      SELECT 
        r.*, 
        t.full_name as tenant_name
      FROM requests r
      LEFT JOIN tenants t ON r.tenant_id = t.id
      ORDER BY r.created_at DESC
    ''');

    return rows.map((e) {
      return RepairRequestModel(
        id: e["id"] as int,
        tenantId: e["tenant_id"] as int,
        title: (e["title"] as String?) ?? "",
        detail: (e["detail"] as String?) ?? "",
        status: RequestStatusX.fromDb(e["status"] as String?),
        adminNote: null, // ✅ không dùng nữa
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (e["created_at"] as int?) ?? 0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
            (e["updated_at"] as int?) ?? 0),
      );
    }).toList();
  }

  // ================= UPDATE STATUS (ADMIN) =================
  Future<void> updateStatus({
    required int id,
    required RequestStatus status,
  }) async {
    final db = await AppDb.instance();

    await db.update(
      "requests",
      {
        "status": status.db, // OPEN/DOING/DONE
        "updated_at": DateTime.now().millisecondsSinceEpoch,
      },
      where: "id = ?",
      whereArgs: [id],
    );

    _emit();
  }

  static void disposeStream() {
    _changes.close();
  }
}
