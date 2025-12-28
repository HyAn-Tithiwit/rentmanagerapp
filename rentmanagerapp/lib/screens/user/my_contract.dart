import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/contract_repo.dart';

class MyContractScreen extends StatelessWidget {
  final UserAccount user;
  final TenantModel tenant;

  const MyContractScreen({
    super.key,
    required this.user,
    required this.tenant,
  });

  // ===== Format tiền VN =====
  static final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}/"
          "${d.month.toString().padLeft(2, '0')}/"
          "${d.year}";

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final repo = ContractRepo();

    return Scaffold(
      appBar: AppBar(title: const Text("Hợp đồng của tôi")),
      body: FutureBuilder<ContractView?>(
        future: repo.getActiveByTenant(tenant.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final c = snap.data;

          if (c == null) {
            return const Center(
              child: Text(
                "Bạn chưa có hợp đồng đang hiệu lực.",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ===== HEADER =====
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: cs.primary.withOpacity(0.08),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: cs.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.description_rounded,
                        color: cs.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Hợp đồng đang hiệu lực",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.roomName,
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ===== MAIN CARD =====
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(24),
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
                    _infoRow(
                      icon: Icons.person_rounded,
                      label: "Người thuê",
                      value: c.tenantName,
                    ),
                    _infoRow(
                      icon: Icons.email_rounded,
                      label: "Email",
                      value: user.email,
                    ),

                    const Divider(height: 28),

                    _infoRow(
                      icon: Icons.home_rounded,
                      label: "Phòng",
                      value: c.roomName,
                    ),
                    _infoRow(
                      icon: Icons.calendar_today_rounded,
                      label: "Ngày bắt đầu",
                      value: _fmtDate(c.startAt),
                    ),
                    _infoRow(
                      icon: Icons.event_busy_rounded,
                      label: "Ngày kết thúc",
                      value: c.endAt == null ? "Không thời hạn" : _fmtDate(c.endAt!),
                    ),

                    const Divider(height: 28),

                    _infoRow(
                      icon: Icons.savings_rounded,
                      label: "Tiền cọc",
                      value: _money(c.deposit),
                    ),
                    _infoRow(
                      icon: Icons.payments_rounded,
                      label: "Giá thuê / tháng",
                      value: _money(c.rentPrice),
                    ),

                    const SizedBox(height: 18),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: _statusChip(
                        text: "Đang hiệu lực",
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===== INFO ROW =====
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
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
