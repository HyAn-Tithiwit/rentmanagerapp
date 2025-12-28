import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../repos/area_repo.dart';

class AreasScreen extends StatefulWidget {
  const AreasScreen({super.key});

  @override
  State<AreasScreen> createState() => _AreasScreenState();
}

class _AreasScreenState extends State<AreasScreen> {
  final repo = AreaRepo();

  Future<List<AreaModel>> load() => repo.getAll();

  // ===================== FORM =====================
  Future<void> _showForm({AreaModel? area}) async {
    final nameCtrl = TextEditingController(text: area?.name ?? "");
    final noteCtrl = TextEditingController(text: area?.note ?? "");

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          area == null ? "Thêm khu trọ" : "Sửa khu trọ",
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Tên khu",
                  hintText: "Ví dụ: Khu A",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: "Ghi chú",
                  hintText: "Tuỳ chọn",
                ),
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
      ),
    );

    if (ok != true) return;

    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;

    if (area == null) {
      await repo.create(name: name, note: noteCtrl.text.trim());
    } else {
      await repo.update(
        id: area.id,
        name: name,
        note: noteCtrl.text.trim(),
      );
    }
    setState(() {});
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          "Xóa khu trọ",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text("Bạn có chắc muốn xóa khu trọ này?"),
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

    await repo.delete(id);
    setState(() {});
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý khu trọ"),
        actions: [
          IconButton(
            tooltip: "Thêm khu trọ",
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(),
          ),
        ],
      ),
      body: FutureBuilder<List<AreaModel>>(
        future: load(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(
              child: Text("Chưa có khu trọ. Bấm (+) để thêm."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final a = list[i];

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
                    // Icon
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: cs.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.maps_home_work_rounded,
                        color: cs.primary,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (a.note?.trim().isNotEmpty ?? false)
                                ? a.note!
                                : "Không có ghi chú",
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Menu
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == "edit") _showForm(area: a);
                        if (v == "del") _delete(a.id);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: "edit",
                          child: Text("Sửa"),
                        ),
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
}
