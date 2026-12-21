import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';

class UserManagementScreen extends StatelessWidget {
  final String currentAdminUid;
  const UserManagementScreen({super.key, required this.currentAdminUid});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản trị Người dùng (Admin)'),
        actions: [
          IconButton(
            tooltip: 'Hồ sơ cá nhân',
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(uid: currentAdminUid),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () => userService.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: userService.getAllUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Lỗi tải danh sách: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('Danh sách người dùng trống.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isMe = user.id == currentAdminUid;
              final isBlocked = user.status == 'Blocked';
              final isAdmin = user.role == 'Admin';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isBlocked
                        ? Colors.red.shade100
                        : Colors.indigo.shade100,
                    child: Icon(
                      isAdmin ? Icons.admin_panel_settings : Icons.person,
                      color: isBlocked ? Colors.red : Colors.indigo,
                    ),
                  ),
                  title: Text(
                    '${user.fullName} ${isMe ? "(Bạn)" : ""}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${user.email}\nSĐT: ${user.phone} | Vai trò: ${user.role} | Trạng thái: ${user.status}',
                  ),
                  isThreeLine: true,
                  trailing: isMe
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'toggle_status') {
                              final newStatus = isBlocked
                                  ? 'Active'
                                  : 'Blocked';
                              await userService.updateUserStatus(
                                user.id,
                                newStatus,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Đã chuyển trạng thái thành $newStatus',
                                  ),
                                ),
                              );
                            } else if (value == 'toggle_role') {
                              final newRole = isAdmin ? 'User' : 'Admin';
                              await userService.updateUserRole(
                                user.id,
                                newRole,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Đã đổi vai trò thành $newRole',
                                  ),
                                ),
                              );
                            } else if (value == 'delete') {
                              await userService.deleteUserRecord(user.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã xóa hồ sơ người dùng!'),
                                ),
                              );
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem(
                              value: 'toggle_status',
                              child: Text(
                                isBlocked
                                    ? 'Mở khóa (Active)'
                                    : 'Khóa (Blocked)',
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle_role',
                              child: Text(
                                isAdmin ? 'Hạ xuống User' : 'Cấp quyền Admin',
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Xóa khỏi CSDL',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
