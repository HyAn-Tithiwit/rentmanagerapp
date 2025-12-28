import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../repos/request_repo.dart';

class MyRequestsScreen extends StatefulWidget {
  final UserAccount user;
  final TenantModel tenant;

  const MyRequestsScreen({
    super.key,
    required this.user,
    required this.tenant,
  });

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  final RequestRepo _repo = RequestRepo();
  List<RepairRequestModel> _items = [];
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _load();

    // admin đổi status / user tạo -> reload
    _sub = _repo.changes.listen((_) {
      if (!mounted) return;
      _load();
    });
  }

  Future<void> _load() async {
    final list = await _repo.getByTenant(widget.tenant.id);
    if (!mounted) return;
    setState(() => _items = list);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Color _statusColor(RequestStatus st) {
    switch (st) {
      case RequestStatus.OPEN:
        return Colors.grey;
      case RequestStatus.DOING:
        return Colors.orange;
      case RequestStatus.DONE:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Yêu cầu sửa chữa")),

      // ===== FAB =====
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Tạo yêu cầu"),
        onPressed: () async {
          await showDialog(
            context: context,
            builder: (_) => _CreateRequestDialog(
              tenantId: widget.tenant.id,
            ),
          );
          _load();
        },
      ),

      body: _items.isEmpty
          ? const Center(
        child: Text(
          "Chưa có yêu cầu sửa chữa",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final r = _items[i];
          final color = _statusColor(r.status);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== ICON =====
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.build_rounded, color: color),
                ),
                const SizedBox(width: 12),

                // ===== INFO =====
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        r.detail,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _statusChip(
                        text: r.status.label,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ===== STATUS CHIP =====
  Widget _statusChip({
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// =======================================================
/// =============== CREATE REQUEST DIALOG =================
/// =======================================================

class _CreateRequestDialog extends StatefulWidget {
  final int tenantId;
  const _CreateRequestDialog({required this.tenantId});

  @override
  State<_CreateRequestDialog> createState() => _CreateRequestDialogState();
}

class _CreateRequestDialogState extends State<_CreateRequestDialog> {
  final titleCtrl = TextEditingController();
  final detailCtrl = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    titleCtrl.dispose();
    detailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      title: const Text(
        "Tạo yêu cầu sửa chữa",
        style: TextStyle(fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _input(
            controller: titleCtrl,
            icon: Icons.title_rounded,
            hint: "Tiêu đề",
          ),
          const SizedBox(height: 12),
          _input(
            controller: detailCtrl,
            icon: Icons.description_rounded,
            hint: "Mô tả chi tiết",
            minLines: 2,
            maxLines: 4,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: sending ? null : () => Navigator.pop(context),
          child: const Text("Hủy"),
        ),
        FilledButton(
          onPressed: sending
              ? null
              : () async {
            final title = titleCtrl.text.trim();
            final detail = detailCtrl.text.trim();
            if (title.isEmpty) return;

            setState(() => sending = true);

            await RequestRepo().create(
              tenantId: widget.tenantId,
              title: title,
              detail: detail,
            );

            if (context.mounted) Navigator.pop(context);
          },
          child: sending
              ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text("Gửi"),
        ),
      ],
    );
  }

  Widget _input({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
