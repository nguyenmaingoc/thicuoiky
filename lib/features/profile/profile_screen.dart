import 'package:flutter/material.dart';
import 'auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const ProfileScreen({
    Key? key,
    this.onLogout,
  }) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color kYellow = Color(0xFF2EC4B6);

  String email = '';
  String gender = 'Khác';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // ================= LOAD USER =================
  Future<void> _loadUser() async {
    final user = await AuthService.currentUser();
    if (!mounted) return;

    setState(() {
      email = user?['email'] ?? '';
      gender = user?['gender'] ?? 'Khác';
      loading = false;
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: kYellow,
        centerTitle: true,
        title: const Text(
          'Hồ sơ',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        children: [
          _profileItem(
            title: 'Ảnh đại diện của tôi',
            trailing: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.teal,
              child: Text(
                email.isNotEmpty ? email[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          _profileItem(title: 'Email', value: email),
          _profileItem(
            title: 'Giới tính',
            value: gender,
            onTap: _showGenderPopup,
          ),
          const SizedBox(height: 16),
          _profileItem(
            title: 'Đổi mật khẩu',
            onTap: _showChangePasswordDialog,
          ),
          _actionItem(
            title: 'Đăng xuất',
            onTap: _logout,
          ),
          _actionItem(
            title: 'Xóa tài khoản',
            textColor: Colors.red,
            onTap: _deleteAccount,
          ),
        ],
      ),
    );
  }

  // ================= ACTIONS =================

  void _logout() {
    AuthService.logout();
    widget.onLogout?.call();
  }

  Future<void> _deleteAccount() async {
    await AuthService.deleteAccount();
    if (!mounted) return;
    widget.onLogout?.call();
  }

  // ================= GIỚI TÍNH =================

  void _showGenderPopup() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _genderButton('Khác'),
              _genderButton('Nữ giới'),
              _genderButton('Nam giới'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _genderButton(String text) {
    return ListTile(
      title: Center(child: Text(text)),
      onTap: () async {
        await AuthService.updateGender(text);
        if (!mounted) return;
        setState(() => gender = text);
        Navigator.pop(context);
      },
    );
  }

  // ================= ĐỔI MẬT KHẨU =================

  void _showChangePasswordDialog() {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    String? error;
    bool loading = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Đổi mật khẩu'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Mật khẩu hiện tại'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Mật khẩu mới'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nhập lại mật khẩu mới',
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: loading
                    ? null
                    : () async {
                        if (newCtrl.text != confirmCtrl.text) {
                          setState(() => error = 'Mật khẩu mới không khớp');
                          return;
                        }

                        setState(() {
                          loading = true;
                          error = null;
                        });

                        final result =
                            await AuthService.changePassword(
                          oldPassword: oldCtrl.text,
                          newPassword: newCtrl.text,
                        );

                        if (result != null) {
                          setState(() {
                            loading = false;
                            error = result;
                          });
                          return;
                        }

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đổi mật khẩu thành công'),
                          ),
                        );
                      },
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= COMMON UI =================

  Widget _profileItem({
    required String title,
    String? value,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      color: Colors.white,
      child: ListTile(
        title: Text(title),
        subtitle: value != null ? Text(value) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _actionItem({
    required String title,
    required VoidCallback onTap,
    Color textColor = Colors.black,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.white,
      child: ListTile(
        title: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
