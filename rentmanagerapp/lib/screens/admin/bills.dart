import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../repos/bill_repo.dart';
import '../../repos/contract_repo.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final billRepo = BillRepo();
  final contractRepo = ContractRepo();

  String _yyyymm(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}";

  // ===================== TẠO HÓA ĐƠN =====================
  Future<void> _openCreate() async {
    final contracts =
    (await contractRepo.getAllViews()).where((c) => c.isActive).toList();

    if (!mounted) return;

    if (contracts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Không có hợp đồng hiệu lực để tạo hóa đơn."),
        ),
      );
      return;
    }

    ContractView selected = contracts.first;

    final monthCtrl = TextEditingController(text: _yyyymm(DateTime.now()));
    final roomFeeCtrl =
    TextEditingController(text: selected.rentPrice.toString());
    final elecCtrl = TextEditingController(text: "0");
    final waterCtrl = TextEditingController(text: "0");
    final netCtrl = TextEditingController(text: "0");
    final otherCtrl = TextEditingController(text: "0");

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          "Tạo hóa đơn tháng",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<ContractView>(
                value: selected,
                items: contracts
                    .map(
                      (c) => DropdownMenuItem(
                    value: c,
                    child: Text("${c.tenantName} • ${c.roomName}"),
                  ),
                )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  selected = v;
                  roomFeeCtrl.text = selected.rentPrice.toString();
                },
                decoration: const InputDecoration(
                  labelText: "Hợp đồng (đang hiệu lực)",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: monthCtrl,
                decoration:
                const InputDecoration(labelText: "Tháng (YYYY-MM)"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: roomFeeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Tiền phòng"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: elecCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Tiền điện"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: waterCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Tiền nước"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: netCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Internet"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: otherCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Khác"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Tạo"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await billRepo.createBill(
      contractId: selected.id,
      billMonth: monthCtrl.text.trim(),
      roomFee:
      int.tryParse(roomFeeCtrl.text.trim()) ?? selected.rentPrice,
      electric: int.tryParse(elecCtrl.text.trim()) ?? 0,
      water: int.tryParse(waterCtrl.text.trim()) ?? 0,
      internet: int.tryParse(netCtrl.text.trim()) ?? 0,
      other: int.tryParse(otherCtrl.text.trim()) ?? 0,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Đã tạo hóa đơn")),
    );
    setState(() {});
  }

  Future<void> _delete(BillView b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Xóa hóa đơn",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          "Xóa hóa đơn tháng ${b.billMonth}\n${b.tenantName} • ${b.roomName}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await billRepo.deleteBill(b.id);
    if (!mounted) return;
    setState(() {});
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hóa đơn"),
        actions: [
          IconButton(
            tooltip: "Tạo hóa đơn tháng",
            onPressed: _openCreate,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<BillView>>(
        future: billRepo.getAllViews(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(
              child: Text("Chưa có hóa đơn. Bấm (+) để tạo."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final b = list[i];
              final paidColor = b.isPaid ? cs.primary : cs.tertiary;
              final paidText =
              b.isPaid ? "Đã thanh toán" : "Chưa thanh toán";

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
                    // Status pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: paidColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border:
                        Border.all(color: paidColor.withOpacity(0.35)),
                      ),
                      child: Text(
                        paidText,
                        style: TextStyle(
                          color: paidColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${b.billMonth} • ${b.tenantName}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            b.roomName,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Tổng ${b.total.vnd()}",
                            style: TextStyle(
                              color: cs.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              _fee("Phòng", b.roomFee),
                              _fee("Điện", b.electric),
                              _fee("Nước", b.water),
                              _fee("Net", b.internet),
                              _fee("Khác", b.other),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Menu
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == "del") _delete(b);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: "del",
                          child: Text("Xóa"),
                        ),
                      ],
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
      "$label ${value.vnd()}",
      style: const TextStyle(fontSize: 12),
    );
  }
}
