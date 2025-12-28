import 'package:sqflite/sqflite.dart';
import '../db/app_db.dart';

class DashboardRepo {
  Future<Map<String, int>> loadAll() async {
    final db = await AppDb.instance();

    // ================= PHÒNG =================
    final roomsEmpty = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM rooms WHERE status = 'EMPTY'",
      ),
    ) ?? 0;

    final roomsRented = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM rooms WHERE status = 'RENTED'",
      ),
    ) ?? 0;

    // ================= DOANH THU =================
    final revenue = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT IFNULL(SUM(total), 0) FROM bills WHERE is_paid = 1",
      ),
    ) ?? 0;

    // ================= YÊU CẦU SỬA =================
    final requests = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM requests WHERE status != 'DONE'",
      ),
    ) ?? 0;

    return {
      "emptyRooms": roomsEmpty,
      "rentedRooms": roomsRented,
      "revenue": revenue,
      "requests": requests,
    };
  }
}
