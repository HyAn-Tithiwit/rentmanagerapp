import 'package:flutter/material.dart';
import '../../db/app_db.dart';

enum AccountFilter { all, admin, user }

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  AccountFilter _filter = AccountFilter.all;

  Future<List<Map<String, dynamic>>> _load() async {
    final db = await AppDb.instance();
    return db.query(
      "users",
      columns: ["id", "name", "email", "role"],
      orderBy: "id DESC",
    );
  }

  Color _roleColor(ColorScheme cs, String role) {
    switch (role.toLowerCase()) {
      case "admin":
        return cs.primary;
      default:
        return cs.onSurfaceVariant;
    }
  }

  List<Map<String, dynamic>> _applyFilter(
      List<Map<String, dynamic>> list,
      ) {
    switch (_filter) {
      case AccountFilter.admin:
        return list.where((u) => u["role"] == "admin").toList();
      case AccountFilter.user:
        return list.where((u) => u["role"] == "user").toList();
      case AccountFilter.all:
      default:
        return list;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget filterChip(String text, AccountFilter f) {
      final selected = _filter == f;
      return InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => setState(() => _filter = f),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? cs.primary.withOpacity(0.12) : cs.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant,
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: selected ? cs.primary : cs.onSurface,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tài khoản & phân quyền"),
      ),
      body: Column(
        children: [
          // ===== FILTER BAR =====
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              children: [
                filterChip("Tất cả", AccountFilter.all),
                const SizedBox(width: 8),
                filterChip("Admin", AccountFilter.admin),
                const SizedBox(width: 8),
                filterChip("User", AccountFilter.user),
              ],
            ),
          ),

          // ===== LIST =====
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _load(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final raw = snap.data!;
                final list = _applyFilter(raw);

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      "Không có tài khoản phù hợp",
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final u = list[i];
                    final role = u["role"] ?? "";
                    final roleColor = _roleColor(cs, role);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 14,
                            offset: const Offset(0, 8),
                            color: Colors.black.withOpacity(0.05),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            height: 46,
                            width: 46,
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              color: roleColor,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u["name"] ?? "—",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  u["email"] ?? "—",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Role pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: roleColor.withOpacity(0.35),
                              ),
                            ),
                            child: Text(
                              role,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                                color: roleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
