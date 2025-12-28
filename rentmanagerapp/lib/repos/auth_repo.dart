import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../db/app_db.dart';
import '../models/models.dart';

class AuthRepo {
  String _hash(String input) => sha256.convert(utf8.encode(input)).toString();

  /// ✅ Register:
  /// - Admin: chỉ cần name/email/password
  /// - User: bắt buộc phone + cccd, và tự tạo tenant (gắn user_id)
  Future<String?> register({
    required Role role,
    required String name,
    required String email,
    required String password,
    String? phone,
    String? cccd,
  }) async {
    final db = await AppDb.instance();
    final e = email.trim().toLowerCase();

    if (name.trim().isEmpty) return "Tên không được trống";
    if (!e.contains("@")) return "Email không hợp lệ";
    if (password.length < 6) return "Mật khẩu tối thiểu 6 ký tự";

    if (role == Role.user) {
      if ((phone ?? "").trim().isEmpty) return "SĐT không được trống";
      if ((cccd ?? "").trim().isEmpty) return "CCCD không được trống";
    }

    try {
      await db.transaction((txn) async {
        // 1) create user
        final userId = await txn.insert("users", {
          "role": role.db,
          "name": name.trim(),
          "email": e,
          "pass_hash": _hash(password),
          "created_at": DateTime.now().millisecondsSinceEpoch,
        });

        // 2) auto create tenant for ROLE.USER
        if (role == Role.user) {
          await txn.insert("tenants", {
            "user_id": userId,
            "full_name": name.trim(),
            "cccd": cccd!.trim(),
            "phone": phone!.trim(),
            "note": null,
            "created_at": DateTime.now().millisecondsSinceEpoch,
          });
        }
      });

      return null;
    } catch (_) {
      return "Email đã tồn tại";
    }
  }

  /// ✅ LOGIN: DB trả role
  Future<UserAccount?> login({
    required String email,
    required String password,
  }) async {
    final db = await AppDb.instance();
    final e = email.trim().toLowerCase();

    final rows = await db.query(
      "users",
      where: "email = ?",
      whereArgs: [e],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final r = rows.first;
    if (r["pass_hash"] != _hash(password)) return null;

    return UserAccount(
      id: r["id"] as int,
      role: RoleX.fromDb(r["role"] as String),
      name: r["name"] as String,
      email: r["email"] as String,
    );
  }
}
