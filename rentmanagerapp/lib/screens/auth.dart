import 'package:flutter/material.dart';
import '../models/models.dart';
import '../repos/auth_repo.dart';
import 'admin/admin_home.dart';
import 'user/user_home.dart';

/// =======================================================
/// ======================= LOGIN ==========================
/// =======================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final repo = AuthRepo();

  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  bool showPass = false;
  bool loading = false;

  String? msg;
  bool isErr = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      msg = null;
      isErr = false;
      loading = true;
    });

    final user = await repo.login(
      email: emailCtrl.text,
      password: passCtrl.text,
    );

    setState(() => loading = false);

    if (user == null) {
      setState(() {
        msg = "Sai email hoặc mật khẩu.";
        isErr = true;
      });
      return;
    }

    if (!mounted) return;

    if (user.role == Role.admin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminHome(user: user)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => UserHome(user: user)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: const Text("Đăng nhập")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ===== HEADER =====
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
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
                  child: Icon(Icons.home_rounded, color: cs.primary, size: 28),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Chào mừng quay lại",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 4),
                    Text("Đăng nhập để tiếp tục"),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _input(
            controller: emailCtrl,
            icon: Icons.email_rounded,
            hint: "Email",
            type: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),

          _input(
            controller: passCtrl,
            icon: Icons.lock_rounded,
            hint: "Mật khẩu",
            obscure: !showPass,
            suffix: IconButton(
              icon: Icon(showPass ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => showPass = !showPass),
            ),
          ),

          if (msg != null) ...[
            const SizedBox(height: 14),
            Text(
              msg!,
              style: TextStyle(
                color: isErr ? cs.error : cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: 22),

          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: loading ? null : submit,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: loading
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text(
                "Đăng nhập",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// =======================================================
/// ====================== REGISTER ========================
/// =======================================================

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final repo = AuthRepo();

  Role role = Role.user;
  bool showPass = false;
  bool loading = false;

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final cccdCtrl = TextEditingController();

  String? msg;
  bool isErr = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    phoneCtrl.dispose();
    cccdCtrl.dispose();
    super.dispose();
  }

  /// ✅ ĐĂNG KÝ → THÀNH CÔNG → TỰ QUAY VỀ LANDING
  Future<void> submit() async {
    setState(() {
      msg = null;
      isErr = false;
      loading = true;
    });

    final err = await repo.register(
      role: role,
      name: nameCtrl.text,
      email: emailCtrl.text,
      password: passCtrl.text,
      phone: role == Role.user ? phoneCtrl.text : null,
      cccd: role == Role.user ? cccdCtrl.text : null,
    );

    setState(() {
      loading = false;
      msg = err ?? "🎉 Đăng ký thành công!";
      isErr = err != null;
    });

    // ❌ nếu lỗi → dừng
    if (err != null) return;

    // ✅ nếu thành công → đợi 1.5s rồi quay về Landing
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isUser = role == Role.user;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: const Text("Đăng ký")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Tạo tài khoản mới",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<Role>(
            value: role,
            items: const [
              DropdownMenuItem(value: Role.user, child: Text("Người thuê")),
              DropdownMenuItem(value: Role.admin, child: Text("Chủ trọ")),
            ],
            onChanged: (v) => setState(() => role = v ?? Role.user),
            decoration: _decor(Icons.badge_rounded, "Vai trò"),
          ),
          const SizedBox(height: 12),

          _input(controller: nameCtrl, icon: Icons.person, hint: "Họ tên"),
          const SizedBox(height: 12),

          _input(
            controller: emailCtrl,
            icon: Icons.email,
            hint: "Email",
            type: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),

          _input(
            controller: passCtrl,
            icon: Icons.lock,
            hint: "Mật khẩu (>= 6 ký tự)",
            obscure: !showPass,
            suffix: IconButton(
              icon: Icon(showPass ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => showPass = !showPass),
            ),
          ),
          const SizedBox(height: 12),

          if (isUser) ...[
            _input(
              controller: phoneCtrl,
              icon: Icons.phone,
              hint: "Số điện thoại",
              type: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _input(
              controller: cccdCtrl,
              icon: Icons.badge,
              hint: "CCCD",
              type: TextInputType.number,
            ),
            const SizedBox(height: 12),
          ],

          if (msg != null) ...[
            const SizedBox(height: 14),
            Text(
              msg!,
              style: TextStyle(
                color: isErr ? cs.error : cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: 22),

          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: loading ? null : submit,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: loading
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text(
                "Đăng ký",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// =======================================================
/// ===================== COMMON UI ========================
/// =======================================================

InputDecoration _decor(IconData icon, String hint) {
  return InputDecoration(
    labelText: hint,
    prefixIcon: Icon(icon),
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
    ),
  );
}

Widget _input({
  required TextEditingController controller,
  required IconData icon,
  required String hint,
  bool obscure = false,
  TextInputType? type,
  Widget? suffix,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: type,
    decoration: InputDecoration(
      labelText: hint,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}
