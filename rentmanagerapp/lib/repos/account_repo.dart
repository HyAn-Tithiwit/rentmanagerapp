import '../db/app_db.dart';
import '../models/models.dart';

class AccountRepo {
  Future<List<UserAccount>> getUsersOnly() async {
    final db = await AppDb.instance();
    final rows = await db.query(
      "users",
      where: "role = ?",
      whereArgs: ["user"],
      orderBy: "id DESC",
    );

    return rows.map((r) => UserAccount(
      id: r["id"] as int,
      role: RoleX.fromDb(r["role"] as String),
      name: r["name"] as String,
      email: r["email"] as String,
    )).toList();
  }
}
