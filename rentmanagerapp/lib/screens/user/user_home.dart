import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../repos/tenant_repo.dart';
import '../landing.dart';

import 'my_room.dart';
import 'my_contract.dart';
import 'my_bills.dart';
import 'my_requests.dart';
import 'notifications.dart';

class UserHome extends StatelessWidget {
  final UserAccount user;
  const UserHome({super.key, required this.user});

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LandingPage()),
          (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TenantModel?>(
      future: TenantRepo().getByUserId(user.id),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snap.hasError) {
          return Scaffold(
            body: Center(child: Text("Lỗi tải dữ liệu: ${snap.error}")),
          );
        }

        final tenant = snap.data;

        // ===== CHƯA ĐƯỢC GÁN TENANT =====
        if (tenant == null) {
          final cs = Theme.of(context).colorScheme;
          return Scaffold(
            appBar: AppBar(
              title: const Text("Người thuê"),
              actions: [
                IconButton(
                  tooltip: "Đăng xuất",
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: () => _logout(context),
                ),
              ],
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: cs.primary.withOpacity(0.08),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: cs.primary.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(Icons.info_rounded, color: cs.primary, size: 30),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Bạn chưa được gán phòng/người thuê.\n"
                            "Hãy liên hệ chủ trọ để gán tài khoản vào Tenant.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),

                      // Debug button (giữ nguyên)
                      SizedBox(
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: () async {
                            await TenantRepo().create(
                              userId: user.id,
                              fullName: user.name,
                              phone: "0999999999",
                              cccd: "000123456789",
                              note: "Auto created",
                            );
                            if (context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => UserHome(user: user)),
                              );
                            }
                          },
                          icon: const Icon(Icons.bug_report_rounded),
                          label: const Text(
                            "Tạo hồ sơ Tenant (Test Mode)",
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return _buildHome(context, tenant);
      },
    );
  }

  Widget _buildHome(BuildContext context, TenantModel tenant) {
    final cs = Theme.of(context).colorScheme;

    Widget quickCard({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant),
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
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: cs.primary),
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Người thuê"),
        automaticallyImplyLeading: false,
        actions: [
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
        children: [
          // ===== HEADER “SANG” =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [cs.primary, cs.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _pill("SĐT: ${tenant.phone ?? '---'}"),
                          _pill("CCCD: ${tenant.cccd ?? '---'}"),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Text(
            "Chức năng",
            style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface),
          ),
          const SizedBox(height: 10),

          // ===== GRID DASHBOARD =====
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.05,
            children: [
              quickCard(
                icon: Icons.meeting_room_rounded,
                title: "Phòng của tôi",
                subtitle: "Thông tin phòng đang thuê",
                onTap: () => _go(context, MyRoomScreen(user: user, tenant: tenant)),
              ),
              quickCard(
                icon: Icons.description_rounded,
                title: "Hợp đồng",
                subtitle: "Thời hạn thuê, tiền cọc",
                onTap: () => _go(context, MyContractScreen(user: user, tenant: tenant)),
              ),
              quickCard(
                icon: Icons.receipt_long_rounded,
                title: "Hóa đơn",
                subtitle: "Theo tháng & trạng thái",
                onTap: () => _go(context, MyBillsScreen(user: user, tenant: tenant)),
              ),
              quickCard(
                icon: Icons.handyman_rounded,
                title: "Sửa chữa",
                subtitle: "Gửi yêu cầu & theo dõi",
                onTap: () => _go(context, MyRequestsScreen(user: user, tenant: tenant)),
              ),
              quickCard(
                icon: Icons.notifications_rounded,
                title: "Thông báo",
                subtitle: "Nhắc hạn, hóa đơn mới...",
                onTap: () => _go(context, const NotificationsScreen()),
              ),
              quickCard(
                icon: Icons.logout_rounded,
                title: "Đăng xuất",
                subtitle: "Thoát khỏi tài khoản",
                onTap: () => _logout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
