import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/contract_repo.dart';
import '../../repos/tenant_repo.dart';
import '../../repos/room_repo.dart';

class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key});

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  final contractRepo = ContractRepo();
  final tenantRepo = TenantRepo();
  final roomRepo = RoomRepo();

  // ===== Format tiền VN =====
  final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  // ===================== TẠO HỢP ĐỒNG =====================
  Future<void> _openCreate() async {
    final tenants = await tenantRepo.getAll();
    final roomsEmpty = await roomRepo.getAll(status: RoomStatus.EMPTY);

    if (!mounted) return;

    if (tenants.isEmpty || roomsEmpty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Thiếu người thuê hoặc phòng trống")),
      );
      return;
    }

    TenantModel tenant = tenants.first;
    RoomModel room = roomsEmpty.first;

    final rentCtrl = TextEditingController(text: room.price.toString());
    final depositCtrl = TextEditingController(text: "0");
    DateTime startAt = DateTime.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setD) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Tạo hợp đồng mới",
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<TenantModel>(
                    value: tenant,
                    items: tenants
                        .map(
                          (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.fullName),
                      ),
                    )
                        .toList(),
                    onChanged: (v) => setD(() => tenant = v!),
                    decoration:
                    const InputDecoration(labelText: "Người thuê"),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<RoomModel>(
                    value: room,
                    items: roomsEmpty
                        .map(
                          (r) => DropdownMenuItem(
                        value: r,
                        child: Text("${r.name} • ${_money(r.price)}"),
                      ),
                    )
                        .toList(),
                    onChanged: (v) {
                      setD(() {
                        room = v!;
                        rentCtrl.text = room.price.toString();
                      });
                    },
                    decoration: const InputDecoration(labelText: "Phòng"),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: rentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Giá thuê"),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Tiền cọc"),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Ngày bắt đầu"),
                    subtitle: Text(_fmt(startAt)),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: startAt,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setD(() => startAt = d);
                    },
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
          );
        },
      ),
    );

    if (ok != true) return;

    await contractRepo.createContract(
      tenantId: tenant.id,
      roomId: room.id,
      deposit: int.parse(depositCtrl.text),
      rentPrice: int.parse(rentCtrl.text),
      startAt: startAt,
    );

    setState(() {});
  }

  // ===================== SỬA HỢP ĐỒNG =====================
  Future<void> _editContract(ContractView c) async {
    final rentCtrl = TextEditingController(text: c.rentPrice.toString());
    final depositCtrl = TextEditingController(text: c.deposit.toString());

    DateTime startAt = c.startAt;
    DateTime? endAt = c.endAt;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setD) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Chỉnh sửa hợp đồng",
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Người thuê: ${c.tenantName}"),
                  Text("Phòng: ${c.roomName}"),
                  const Divider(),
                  TextField(
                    controller: rentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Giá thuê"),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Tiền cọc"),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Ngày bắt đầu"),
                    subtitle: Text(_fmt(startAt)),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: startAt,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setD(() => startAt = d);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Ngày kết thúc"),
                    subtitle:
                    Text(endAt == null ? "Không thời hạn" : _fmt(endAt!)),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: endAt ?? startAt,
                        firstDate: startAt,
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setD(() => endAt = d);
                    },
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
                child: const Text("Lưu"),
              ),
            ],
          );
        },
      ),
    );

    if (ok != true) return;

    await contractRepo.updateContract(
      contractId: c.id,
      rentPrice: int.parse(rentCtrl.text),
      deposit: int.parse(depositCtrl.text),
      startAt: startAt,
      endAt: endAt,
    );

    setState(() {});
  }

  // ===================== TRẠNG THÁI =====================
  ({String text, Color color}) _contractStatus(
      ColorScheme cs, ContractView c) {
    if (!c.isActive) {
      return (text: "Đã kết thúc", color: cs.onSurfaceVariant);
    }

    if (c.endAt == null) {
      return (text: "Không thời hạn", color: cs.primary);
    }

    final today = DateTime.now();
    final diff = c.endAt!
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;

    if (diff < 0) return (text: "Quá hạn ${diff.abs()} ngày", color: cs.error);
    if (diff == 0) return (text: "Hết hạn hôm nay", color: cs.error);
    if (diff <= 7) {
      return (text: "Sắp hết hạn ($diff ngày)", color: cs.tertiary);
    }

    return (text: "Còn hạn ($diff ngày)", color: cs.primary);
  }

  Widget _statusChip(ColorScheme cs, ContractView c) {
    final st = _contractStatus(cs, c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: st.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        st.text,
        style: TextStyle(
          color: st.color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hợp đồng"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Tạo hợp đồng",
            onPressed: _openCreate,
          ),
        ],
      ),
      body: FutureBuilder<List<ContractView>>(
        future: contractRepo.getAllViews(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text("Chưa có hợp đồng"));
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];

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
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: cs.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.description_rounded,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${c.tenantName} • ${c.roomName}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Bắt đầu: ${_fmt(c.startAt)}",
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Kết thúc: ${c.endAt == null ? "Không thời hạn" : _fmt(c.endAt!)}",
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Cọc ${_money(c.deposit)} • Giá ${_money(c.rentPrice)}",
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          _statusChip(cs, c),
                        ],
                      ),
                    ),

                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == "edit") _editContract(c);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: "edit",
                          child: Text("Chỉnh sửa"),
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

  static String _fmt(DateTime d) => "${d.day}/${d.month}/${d.year}";
}
