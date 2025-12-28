import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../repos/area_repo.dart';
import '../../repos/room_repo.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final _areaRepo = AreaRepo();
  final _roomRepo = RoomRepo();

  List<AreaModel> _areas = [];
  List<RoomModel> _rooms = [];

  AreaModel? _selectedArea;
  RoomStatus? _selectedStatus;

  bool _isLoading = true;

  static final NumberFormat _vnMoney = NumberFormat.decimalPattern('vi_VN');
  String _money(int v) => "${_vnMoney.format(v)}đ";

  static const int _allAreasValue = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    final areas = await _areaRepo.getAll();
    final rooms = await _roomRepo.getAll(
      areaId: _selectedArea?.id,
      status: _selectedStatus,
    );

    setState(() {
      _areas = areas;
      _rooms = rooms;
      _isLoading = false;
    });
  }

  // ================= DIALOG =================

  void _showRoomDialog({RoomModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? "");
    final priceCtrl =
    TextEditingController(text: existing?.price.toString() ?? "");
    final sizeCtrl =
    TextEditingController(text: existing?.areaSize?.toString() ?? "");

    RoomStatus status = existing?.status ?? RoomStatus.EMPTY;
    int? areaId =
        existing?.areaId ?? _selectedArea?.id ?? (_areas.isNotEmpty ? _areas.first.id : null);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? "Thêm Phòng" : "Sửa Phòng"),
        content: StatefulBuilder(
          builder: (context, setInnerState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(labelText: "Thuộc khu/dãy"),
                    value: areaId,
                    items: _areas
                        .map((a) =>
                        DropdownMenuItem(value: a.id, child: Text(a.name)))
                        .toList(),
                    onChanged: (v) => setInnerState(() => areaId = v),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration:
                    const InputDecoration(labelText: "Tên phòng (P101...)"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: "Giá thuê (VNĐ)"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sizeCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: "Diện tích (m²)"),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<RoomStatus>(
                    decoration: const InputDecoration(labelText: "Trạng thái"),
                    value: status,
                    items: RoomStatus.values
                        .map((s) =>
                        DropdownMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    onChanged: (v) =>
                        setInnerState(() => status = v ?? status),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () async {
              if (areaId == null || nameCtrl.text.trim().isEmpty) return;

              final price = int.tryParse(priceCtrl.text) ?? 0;
              final size = double.tryParse(sizeCtrl.text);

              if (existing == null) {
                await _roomRepo.create(
                  areaId: areaId!,
                  name: nameCtrl.text.trim(),
                  price: price,
                  areaSize: size,
                  status: status,
                );
              } else {
                await _roomRepo.update(
                  id: existing.id,
                  areaId: areaId!,
                  name: nameCtrl.text.trim(),
                  price: price,
                  areaSize: size,
                  status: status,
                );
              }
              Navigator.pop(ctx);
              _load();
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Xóa phòng này?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Hủy")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
            const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _roomRepo.delete(id);
      _load();
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAreaValue = _selectedArea?.id ?? _allAreasValue;

    return Scaffold(
      appBar: AppBar(title: const Text("Quản lý Phòng")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_areas.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Cần tạo Khu/Dãy trước khi tạo Phòng"),
              ),
            );
            return;
          }
          _showRoomDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text("Thêm phòng"),
      ),
      body: Column(
        children: [
          // ===== FILTER (SANG) =====
          Container(
            margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                  color: Colors.black.withOpacity(0.05),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isDense: true,
                      value: selectedAreaValue,
                      items: [
                        const DropdownMenuItem(
                          value: _allAreasValue,
                          child: Text("Tất cả khu vực"),
                        ),
                        ..._areas.map((a) => DropdownMenuItem(
                            value: a.id, child: Text(a.name))),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _selectedArea = v == _allAreasValue
                              ? null
                              : _areas.firstWhere((e) => e.id == v);
                        });
                        _load();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButtonHideUnderline(
                  child: DropdownButton<RoomStatus?>(
                    isDense: true,
                    value: _selectedStatus,
                    hint: const Text("Trạng thái"),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text("Tất cả")),
                      ...RoomStatus.values.map(
                            (s) =>
                            DropdownMenuItem(value: s, child: Text(s.label)),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() => _selectedStatus = v);
                      _load();
                    },
                  ),
                ),
              ],
            ),
          ),

          // ===== LIST =====
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _rooms.isEmpty
                ? const Center(child: Text("Chưa có phòng nào"))
                : ListView.builder(
              padding: const EdgeInsets.only(bottom: 90),
              itemCount: _rooms.length,
              itemBuilder: (context, i) {
                final r = _rooms[i];
                final areaName = _areas
                    .firstWhere(
                      (a) => a.id == r.areaId,
                  orElse: () =>
                      AreaModel(id: -1, name: "Unknown"),
                )
                    .name;

                Color statusColor = Colors.grey;
                if (r.status == RoomStatus.EMPTY)
                  statusColor = Colors.green;
                if (r.status == RoomStatus.RENTED)
                  statusColor = Colors.red;
                if (r.status == RoomStatus.FIXING)
                  statusColor = Colors.orange;

                return Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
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
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color:
                          statusColor.withOpacity(0.15),
                          borderRadius:
                          BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.meeting_room_rounded,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              areaName,
                              style: TextStyle(
                                color:
                                cs.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _money(r.price),
                              style: TextStyle(
                                color: cs.primary,
                                fontWeight:
                                FontWeight.w900,
                              ),
                            ),
                            if (r.areaSize != null)
                              Text(
                                "Diện tích ${r.areaSize} m²",
                                style: TextStyle(
                                  color:
                                  cs.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton(
                        onSelected: (v) {
                          if (v == 'edit')
                            _showRoomDialog(existing: r);
                          if (v == 'delete') _delete(r.id);
                        },
                        itemBuilder: (ctx) => const [
                          PopupMenuItem(
                              value: 'edit', child: Text("Sửa")),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text("Xóa",
                                style: TextStyle(
                                    color: Colors.red)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
