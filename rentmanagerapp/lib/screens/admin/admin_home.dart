import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../landing.dart';
import '../../repos/dashboard_repo.dart';

// Admin screens
import 'areas.dart';
import 'rooms.dart';
import 'tenants.dart';
import 'contracts.dart';
import 'bills.dart';
import 'payments.dart';
import 'requests.dart';
import 'analytics.dart';
import 'accounts.dart';
import 'announcements.dart';

class AdminHome extends StatelessWidget {
  final UserAccount user;
  const AdminHome({super.key, required this.user});

  // format tiền VN
  static final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dashRepo = DashboardRepo();

    void go(Widget page) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    }

    void logout() {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LandingPage()),
            (r) => false,
      );
    }

    Widget statCard({
      required String title,
      required String value,
      required IconData icon,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: cs.surface,
            border: Border.all(color: cs.outlineVariant),
            boxShadow: [
              BoxShadow(
                blurRadius: 14,
                offset: const Offset(0, 8),
                color: Colors.black.withOpacity(0.04),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: cs.primary.withOpacity(0.12),
                ),
                child: Icon(icon, color: cs.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      );
    }

    Widget gridBtn({
      required String title,
      required String subtitle,
      required IconData icon,
      required VoidCallback onTap,
      bool danger = false,
    }) {
      final iconColor = danger ? cs.error : cs.primary;
      final iconBg =
      danger ? cs.error.withOpacity(0.12) : cs.primary.withOpacity(0.12);

      return InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: cs.surface,
            border: Border.all(color: cs.outlineVariant),
            boxShadow: [
              BoxShadow(
                blurRadius: 14,
                offset: const Offset(0, 8),
                color: Colors.black.withOpacity(0.04),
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
                  borderRadius: BorderRadius.circular(16),
                  color: iconBg,
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // ✅ XÓA MŨI TÊN GÓC TRÁI
        title: const Text("Admin"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(18),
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
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Xin chào, ${user.name}",
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Stats
          FutureBuilder<Map<String, int>>(
            future: dashRepo.loadAll(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final d = snap.data!;
              return Column(
                children: [
                  Row(
                    children: [
                      statCard(
                        title: "Phòng trống",
                        value: "${d["emptyRooms"]}",
                        icon: Icons.meeting_room_rounded,
                      ),
                      const SizedBox(width: 10),
                      statCard(
                        title: "Đang thuê",
                        value: "${d["rentedRooms"]}",
                        icon: Icons.home_work_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      statCard(
                        title: "Doanh thu",
                        value: _money(d["revenue"] ?? 0),
                        icon: Icons.query_stats_rounded,
                      ),
                      const SizedBox(width: 10),
                      statCard(
                        title: "Yêu cầu sửa",
                        value: "${d["requests"]}",
                        icon: Icons.handyman_rounded,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          Text(
            "Chức năng chính",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.03,
            children: [
              gridBtn(
                title: "Khu/Dãy trọ",
                subtitle: "Quản lý khu",
                icon: Icons.maps_home_work_rounded,
                onTap: () => go(const AreasScreen()),
              ),
              gridBtn(
                title: "Phòng",
                subtitle: "Quản lý phòng",
                icon: Icons.apartment_rounded,
                onTap: () => go(const RoomsScreen()),
              ),
              gridBtn(
                title: "Người thuê",
                subtitle: "Quản lý khách thuê",
                icon: Icons.people_alt_rounded,
                onTap: () => go(const TenantsScreen()),
              ),
              gridBtn(
                title: "Hợp đồng",
                subtitle: "Quản lý hợp đồng",
                icon: Icons.description_rounded,
                onTap: () => go(const ContractsScreen()),
              ),
              gridBtn(
                title: "Hóa đơn",
                subtitle: "Lập hóa đơn",
                icon: Icons.receipt_long_rounded,
                onTap: () => go(const BillsScreen()),
              ),
              gridBtn(
                title: "Thanh toán",
                subtitle: "Theo dõi thanh toán",
                icon: Icons.payments_rounded,
                onTap: () => go(const PaymentsScreen()),
              ),
              gridBtn(
                title: "Doanh thu",
                subtitle: "Thống kê",
                icon: Icons.trending_up_rounded,
                onTap: () => go(const AnalyticsScreen()),
              ),
              gridBtn(
                title: "Sửa chữa",
                subtitle: "Yêu cầu sửa",
                icon: Icons.handyman_rounded,
                onTap: () => go(const AdminRequestsScreen()),
              ),
              gridBtn(
                title: "Thông báo",
                subtitle: "Quản lý thông báo",
                icon: Icons.campaign_rounded,
                onTap: () => go(const AdminAnnouncementsScreen()),
              ),
              gridBtn(
                title: "Đăng xuất",
                subtitle: "Thoát tài khoản",
                icon: Icons.logout_rounded,
                onTap: logout,
                danger: true,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: cs.outlineVariant),
            ),
            child: ListTile(
              leading: Icon(Icons.manage_accounts_rounded, color: cs.primary),
              title: const Text(
                "Tài khoản & phân quyền",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: const Text("Quản lý user/admin"),
              onTap: () => go(const AccountsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
