import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../repos/request_repo.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  final RequestRepo _repo = RequestRepo();
  List<RepairRequestModel> _items = [];
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _load();

    // lắng nghe thay đổi từ repo
    _sub = _repo.changes.listen((_) {
      if (!mounted) return;
      _load();
    });
  }

  Future<void> _load() async {
    final list = await _repo.getAll();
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

  // chỉ update DB – repo tự emit
  Future<void> _setStatus(RepairRequestModel r, RequestStatus st) async {
    await _repo.updateStatus(id: r.id, status: st);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Yêu cầu sửa chữa"),
      ),
      body: _items.isEmpty
          ? Center(
        child: Text(
          "Chưa có yêu cầu sửa chữa",
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final r = _items[i];
          final color = _statusColor(r.status);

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon + status
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.build_rounded,
                    color: color,
                  ),
                ),

                const SizedBox(width: 12),

                // Content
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
                      const SizedBox(height: 4),
                      Text(
                        "Người thuê ID: ${r.tenantId}",
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        r.detail,
                        style: const TextStyle(height: 1.3),
                      ),
                    ],
                  ),
                ),

                // Status menu
                PopupMenuButton<RequestStatus>(
                  tooltip: "Cập nhật trạng thái",
                  onSelected: (st) => _setStatus(r, st),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: RequestStatus.OPEN,
                      child: Text("Chưa xử lý"),
                    ),
                    PopupMenuItem(
                      value: RequestStatus.DOING,
                      child: Text("Đang xử lý"),
                    ),
                    PopupMenuItem(
                      value: RequestStatus.DONE,
                      child: Text("Hoàn thành"),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      r.status.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
