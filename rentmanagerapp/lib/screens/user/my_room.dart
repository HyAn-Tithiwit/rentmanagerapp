import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/contract_repo.dart';
import '../../repos/room_repo.dart';

class MyRoomScreen extends StatelessWidget {
  final UserAccount user;
  final TenantModel tenant;

  const MyRoomScreen({
    super.key,
    required this.user,
    required this.tenant,
  });

  // ===== Format tiền VN =====
  static final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  String _area(double? v) {
    if (v == null) return "—";
    final s = v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return "$s m²";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final contractRepo = ContractRepo();
    final roomRepo = RoomRepo();

    return Scaffold(
      appBar: AppBar(title: const Text("Phòng của tôi")),
      body: FutureBuilder<ContractView?>(
        future: contractRepo.getActiveByTenant(tenant.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final contract = snap.data;
          if (contract == null) {
            return const Center(
              child: Text(
                "Bạn chưa có hợp đồng đang hiệu lực.",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            );
          }

          return FutureBuilder<RoomModel?>(
            future: roomRepo.getById(contract.roomId),
            builder: (context, roomSnap) {
              if (roomSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final room = roomSnap.data;
              if (room == null) {
                return const Center(child: Text("Không tìm thấy phòng."));
              }

              final statusColor = room.status.badgeColor(cs);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ===== HEADER CARD =====
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: statusColor.withOpacity(0.10),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 54,
                          width: 54,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.meeting_room_rounded,
                            color: statusColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                room.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _statusChip(
                                text: room.status.label,
                                color: statusColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===== MAIN INFO CARD =====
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
                        const Text(
                          "Thông tin phòng",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 14),

                        _infoRow(
                          icon: Icons.payments_rounded,
                          label: "Giá thuê / tháng",
                          value: _money(contract.rentPrice),
                          strong: true,
                        ),
                        _infoRow(
                          icon: Icons.square_foot_rounded,
                          label: "Diện tích",
                          value: _area(room.areaSize),
                        ),

                        const Divider(height: 28),

                        const Text(
                          "Thông tin người thuê",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 14),

                        _infoRow(
                          icon: Icons.person_rounded,
                          label: "Người thuê",
                          value: tenant.fullName,
                          strong: true,
                        ),
                        _infoRow(
                          icon: Icons.email_rounded,
                          label: "Email",
                          value: user.email,
                        ),
                        _infoRow(
                          icon: Icons.phone_rounded,
                          label: "SĐT",
                          value: tenant.phone ?? "—",
                        ),
                        _infoRow(
                          icon: Icons.badge_rounded,
                          label: "CCCD",
                          value: tenant.cccd ?? "—",
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ===== CHIP =====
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

  // ===== INFO ROW =====
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    bool strong = false,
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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
