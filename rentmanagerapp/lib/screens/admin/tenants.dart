import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/models.dart';
import '../../db/app_db.dart';
import '../../repos/tenant_repo.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  final TenantRepo _tenantRepo = TenantRepo();

  final TextEditingController _searchCtrl = TextEditingController();
  bool _searching = false;

  bool _loading = true;
  List<_TenantRow> _all = [];
  List<_TenantRow> _filtered = [];

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final rows = await _loadTenantsWithEmail();

    if (!mounted) return;
    setState(() {
      _all = rows;
      _filtered = rows;
      _loading = false;
    });
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = List.of(_all));
      return;
    }

    bool match(String? s) => (s ?? "").toLowerCase().contains(q);

    setState(() {
      _filtered = _all.where((t) {
        return match(t.tenant.fullName) ||
            match(t.tenant.phone) ||
            match(t.tenant.cccd) ||
            match(t.email);
      }).toList();
    });
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchCtrl.clear();
        _filtered = List.of(_all);
      }
    });
  }

  // ================= DETAIL =================

  Future<void> _openDetail(_TenantRow row) async {
    final t = row.tenant;
    final cs = Theme.of(context).colorScheme;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          t.fullName,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _infoRow("Email", row.email ?? "—"),
            _infoRow("SĐT", t.phone ?? "—"),
            _infoRow("CCCD", t.cccd ?? "—"),
            _infoRow(
              "Ghi chú",
              (t.note?.trim().isEmpty ?? true) ? "—" : t.note!.trim(),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Text(
                "Tenant ID: ${t.id}\nUser ID: ${t.userId ?? "—"}",
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          ),
        ],
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
          controller: _searchCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Tìm theo tên / SĐT / CCCD / email",
            border: InputBorder.none,
          ),
        )
            : const Text("Người thuê"),
        actions: [
          IconButton(
            tooltip: _searching ? "Đóng tìm kiếm" : "Tìm kiếm",
            icon: Icon(
              _searching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
          ? Center(
        child: Text(
          _searching
              ? "Không tìm thấy người thuê phù hợp."
              : "Chưa có người thuê.",
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(
          left: 14,
          right: 14,
          top: 10,
          bottom: 20,
        ),
        itemCount: _filtered.length,
        itemBuilder: (_, i) {
          final row = _filtered[i];
          final t = row.tenant;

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
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => _openDetail(row),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: cs.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          row.email ?? "—",
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (t.cccd != null)
                              Text(
                                "CCCD: ${t.cccd}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            if (t.phone != null) ...[
                              const SizedBox(width: 10),
                              Text(
                                "SĐT: ${t.phone}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= HELPER =================

  Widget _infoRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= DB =================

  Future<List<_TenantRow>> _loadTenantsWithEmail() async {
    final db = await AppDb.instance();

    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT 
        t.id AS tenant_id,
        t.user_id AS user_id,
        t.full_name AS full_name,
        t.phone AS phone,
        t.cccd AS cccd,
        t.note AS note,
        u.email AS email
      FROM tenants t
      LEFT JOIN users u ON u.id = t.user_id
      ORDER BY t.id DESC
    ''');

    return rows.map((e) {
      final tenant = TenantModel(
        id: e['tenant_id'] as int,
        userId: e['user_id'] as int?,
        fullName: (e['full_name'] as String?) ?? "",
        phone: e['phone'] as String?,
        cccd: e['cccd'] as String?,
        note: e['note'] as String?,
      );
      return _TenantRow(
        tenant: tenant,
        email: e['email'] as String?,
      );
    }).toList();
  }
}

class _TenantRow {
  final TenantModel tenant;
  final String? email;

  _TenantRow({required this.tenant, required this.email});
}
