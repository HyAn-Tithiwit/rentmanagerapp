import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/bill_repo.dart';

class MyBillsScreen extends StatelessWidget {
  final UserAccount user;
  final TenantModel tenant;

  const MyBillsScreen({
    super.key,
    required this.user,
    required this.tenant,
  });

  // ===== Format tiền VN =====
  static final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  String _fmtDate(DateTime? d) {
    if (d == null) return "-";
    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/"
        "${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Hóa đơn của tôi")),
      body: FutureBuilder<List<BillModel>>(
        future: BillRepo().getByTenant(tenant.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(child: Text("Lỗi: ${snap.error}"));
          }

          final bills = snap.data ?? [];
          if (bills.isEmpty) {
            return const Center(child: Text("Chưa có hóa đơn"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: bills.length,
            itemBuilder: (_, i) {
              final b = bills[i];
              final paid = b.isPaid;
              final statusColor = paid ? Colors.green : cs.error;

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
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // ===== INFO =====
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tháng ${b.billMonth}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),

                          Text(
                            "Tổng: ${_money(b.total)}",
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),

                          Row(
                            children: [
                              _statusChip(
                                text: paid ? "Đã thanh toán" : "Chưa thanh toán",
                                color: statusColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Ngày TT: ${_fmtDate(b.paidAt)}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ===== ACTION =====
                    IconButton(
                      tooltip: "Xem chi tiết",
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => _BillDetailDialog(
                            bill: b,
                            money: _money,
                          ),
                        );
                      },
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

  Widget _statusChip({
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
/// ================== BILL DETAIL DIALOG =================
/// =======================================================

class _BillDetailDialog extends StatelessWidget {
  final BillModel bill;
  final String Function(int) money;

  const _BillDetailDialog({
    required this.bill,
    required this.money,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      title: Text(
        "Hóa đơn ${bill.billMonth}",
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row("Tiền phòng", money(bill.roomFee)),
          _row("Điện", money(bill.electric)),
          _row("Nước", money(bill.water)),
          _row("Internet", money(bill.internet)),
          _row("Khác", money(bill.other)),
          const Divider(height: 24),
          _row("Tổng cộng", money(bill.total), bold: true),
          const SizedBox(height: 8),
          _row(
            "Trạng thái",
            bill.isPaid ? "Đã thanh toán" : "Chưa thanh toán",
            color: bill.isPaid ? Colors.green : cs.error,
            bold: true,
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Đóng"),
        ),
      ],
    );
  }

  Widget _row(
      String label,
      String value, {
        bool bold = false,
        Color? color,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
