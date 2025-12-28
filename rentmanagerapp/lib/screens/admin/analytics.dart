import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../repos/analytics_repo.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final repo = AnalyticsRepo();

  List<int> _years = [];
  int _selectedYear = DateTime.now().year;
  late Future<AnalyticsData> _future;

  // format tiền VN
  final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  @override
  void initState() {
    super.initState();
    _initYears();
  }

  Future<void> _initYears() async {
    final years = await repo.getAvailableYears();
    if (!mounted) return;

    setState(() {
      _years = years.isNotEmpty ? years : [DateTime.now().year];
      _selectedYear = _years.first;
      _future = repo.loadByYear(year: _selectedYear, topRoomLimit: 5);
    });
  }

  void _reload() {
    setState(() {
      _future = repo.loadByYear(year: _selectedYear, topRoomLimit: 5);
    });
  }

  String _monthLabel(String ym) {
    if (!ym.contains("-")) return ym;
    final p = ym.split("-");
    return p.length == 2 ? "Tháng ${p[1]}" : ym;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_years.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Doanh thu & Công nợ"),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedYear,
              items: _years
                  .map(
                    (y) => DropdownMenuItem(
                  value: y,
                  child: Text("$y"),
                ),
              )
                  .toList(),
              onChanged: (y) {
                if (y == null) return;
                setState(() => _selectedYear = y);
                _reload();
              },
            ),
          ),
          IconButton(
            tooltip: "Làm mới",
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<AnalyticsData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Lỗi: ${snap.error}"));
          }

          final data = snap.data!;
          final months = data.revenueByMonth;

          return ListView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            children: [
              // ===== STAT CARDS =====
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      cs: cs,
                      title: "Doanh thu $_selectedYear",
                      value: _money(data.totalRevenue),
                      icon: Icons.trending_up_rounded,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statCard(
                      cs: cs,
                      title: "Công nợ $_selectedYear",
                      value: _money(data.totalDebt),
                      icon: Icons.account_balance_wallet_rounded,
                      color: cs.error,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ===== REVENUE BY MONTH =====
              Text(
                "Doanh thu theo tháng",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),

              Container(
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
                child: months.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(8),
                  child:
                  Text("Năm này chưa có hóa đơn đã thanh toán."),
                )
                    : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 44,
                    dataRowMinHeight: 44,
                    dataRowMaxHeight: 56,
                    columns: const [
                      DataColumn(
                        label: Text(
                          "Tháng",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Doanh thu",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        numeric: true,
                      ),
                    ],
                    rows: months.map((m) {
                      return DataRow(
                        cells: [
                          DataCell(Text(_monthLabel(m.month))),
                          DataCell(
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                _money(m.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ===== TOP DEBT ROOMS =====
              Text(
                "Top phòng công nợ",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),

              Container(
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
                child: data.topDebtRooms.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    "Không có công nợ (tất cả hóa đơn đã thanh toán).",
                  ),
                )
                    : Column(
                  children: data.topDebtRooms.map((r) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: cs.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: cs.error.withOpacity(0.12),
                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.home_rounded,
                              color: cs.error,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.roomName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Chưa thu ${r.unpaidCount} hóa đơn",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _money(r.debt),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: cs.error,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===== STAT CARD =====
  Widget _statCard({
    required ColorScheme cs,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
