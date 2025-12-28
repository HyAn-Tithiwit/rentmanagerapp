import 'package:sqflite/sqflite.dart';
import '../db/app_db.dart';

class MonthlyRevenue {
  final String month; // YYYY-MM
  final int total;
  MonthlyRevenue({required this.month, required this.total});
}

class RoomDebtRow {
  final int roomId;
  final String roomName;
  final int debt;
  final int unpaidCount;

  RoomDebtRow({
    required this.roomId,
    required this.roomName,
    required this.debt,
    required this.unpaidCount,
  });
}

class AnalyticsData {
  final int totalRevenue; // tổng đã thu (theo năm)
  final int totalDebt; // tổng công nợ (theo năm)
  final List<MonthlyRevenue> revenueByMonth; // theo năm
  final List<RoomDebtRow> topDebtRooms; // theo năm

  AnalyticsData({
    required this.totalRevenue,
    required this.totalDebt,
    required this.revenueByMonth,
    required this.topDebtRooms,
  });
}

class AnalyticsRepo {
  /// year: 2025, 2026...
  Future<AnalyticsData> loadByYear({
    required int year,
    int topRoomLimit = 5,
  }) async {
    final db = await AppDb.instance();
    final yearPrefix = "$year-"; // dùng LIKE '2025-%'

    // ===== Tổng doanh thu năm (đã thanh toán) =====
    final totalRevenue = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT IFNULL(SUM(total), 0) FROM bills WHERE is_paid = 1 AND bill_month LIKE ?",
        ["$yearPrefix%"],
      ),
    ) ??
        0;

    // ===== Tổng công nợ năm (chưa thanh toán) =====
    final totalDebt = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT IFNULL(SUM(total), 0) FROM bills WHERE is_paid = 0 AND bill_month LIKE ?",
        ["$yearPrefix%"],
      ),
    ) ??
        0;

    // ===== Doanh thu theo tháng trong năm (đã thanh toán) =====
    final revenueRows = await db.rawQuery('''
      SELECT bill_month as month, IFNULL(SUM(total), 0) as total
      FROM bills
      WHERE is_paid = 1 AND bill_month LIKE ?
      GROUP BY bill_month
      ORDER BY bill_month ASC
    ''', ["$yearPrefix%"]);

    final revenueByMonth = revenueRows.map((e) {
      return MonthlyRevenue(
        month: (e["month"] as String?) ?? "",
        total: (e["total"] as int?) ?? 0,
      );
    }).toList();

    // ===== Top phòng công nợ trong năm (bills chưa thanh toán) =====
    final debtRows = await db.rawQuery('''
      SELECT 
        r.id as room_id,
        r.name as room_name,
        IFNULL(SUM(b.total), 0) as debt,
        COUNT(b.id) as unpaid_count
      FROM bills b
      JOIN contracts c ON c.id = b.contract_id
      JOIN rooms r ON r.id = c.room_id
      WHERE b.is_paid = 0 AND b.bill_month LIKE ?
      GROUP BY r.id, r.name
      ORDER BY debt DESC
      LIMIT ?
    ''', ["$yearPrefix%", topRoomLimit]);

    final topDebtRooms = debtRows.map((e) {
      return RoomDebtRow(
        roomId: (e["room_id"] as int?) ?? 0,
        roomName: (e["room_name"] as String?) ?? "",
        debt: (e["debt"] as int?) ?? 0,
        unpaidCount: (e["unpaid_count"] as int?) ?? 0,
      );
    }).toList();

    return AnalyticsData(
      totalRevenue: totalRevenue,
      totalDebt: totalDebt,
      revenueByMonth: revenueByMonth,
      topDebtRooms: topDebtRooms,
    );
  }

  /// Lấy danh sách năm có dữ liệu bills (để dropdown năm)
  Future<List<int>> getAvailableYears() async {
    final db = await AppDb.instance();

    final rows = await db.rawQuery('''
      SELECT DISTINCT SUBSTR(bill_month, 1, 4) AS y
      FROM bills
      WHERE bill_month IS NOT NULL AND bill_month != ''
      ORDER BY y DESC
    ''');

    final years = <int>[];
    for (final r in rows) {
      final s = (r["y"] as String?) ?? "";
      final y = int.tryParse(s);
      if (y != null) years.add(y);
    }
    return years;
  }
}
