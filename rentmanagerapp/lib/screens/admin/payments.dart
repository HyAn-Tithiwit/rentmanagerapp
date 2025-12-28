import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/bill_repo.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final billRepo = BillRepo();

  // format tiền VN
  final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  // search
  bool _searching = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _q = "";

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _q = "";
        _searchCtrl.clear();
      }
    });
  }

  List<BillView> _filter(List<BillView> list) {
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return list;

    return list.where((b) {
      return b.tenantName.toLowerCase().contains(q) ||
          b.roomName.toLowerCase().contains(q) ||
          b.billMonth.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _markPaid(BillView b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          "Xác nhận thanh toán",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${b.billMonth}"),
            const SizedBox(height: 4),
            Text("${b.tenantName} • ${b.roomName}"),
            const SizedBox(height: 10),
            Text(
              "Tổng tiền: ${_money(b.total)}",
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Đã thanh toán"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await billRepo.markPaid(b.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Đã cập nhật trạng thái thanh toán")),
    );
    setState(() {});
  }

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
            hintText: "Tìm theo tên / phòng / tháng",
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _q = v),
        )
            : const Text("Thanh toán"),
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
      body: FutureBuilder<List<BillView>>(
        future: billRepo.getAllViews(paid: false),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final raw = snap.data!;
          final list = _filter(raw);

          if (raw.isEmpty) {
            return const Center(
              child: Text("Không có hóa đơn chưa thanh toán 🎉"),
            );
          }

          if (list.isEmpty) {
            return Center(
              child: Text(
                "Không tìm thấy kết quả phù hợp.",
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final b = list[i];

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      b.billMonth,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${b.tenantName} • ${b.roomName}",
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Tổng tiền
                    Text(
                      _money(b.total),
                      style: TextStyle(
                        color: cs.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Chi tiết phí
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _fee("Điện", b.electric),
                        _fee("Nước", b.water),
                        _fee("Net", b.internet),
                        _fee("Khác", b.other),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Action
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => _markPaid(b),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                        ),
                        label: const Text("Xác nhận"),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _fee(String label, int value) {
    return Text(
      "$label ${_money(value)}",
      style: const TextStyle(fontSize: 12),
    );
  }
}
