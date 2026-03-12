import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/friend_service.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final authService = AuthService();
    final chatService = ChatService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách chat'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton(
              icon: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'logout',
                  child: Text('Đăng xuất'),
                ),
              ],
              onSelected: (value) async {
                if (value == 'logout') {
                  await authService.logout();
                }
              },
            ),
          ),
        ],
      ),

      /// 🔹 DANH SÁCH USER
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs
              .where((doc) => doc.id != currentUser!.uid)
              .toList();

          if (docs.isEmpty) {
            return const Center(child: Text('Chưa có người dùng'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final isOnline = data['isOnline'] == true;

              final friendId = doc.id;
              final currentUserId = currentUser!.uid;

              return ListTile(
                leading: Stack(
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    if (isOnline)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),

                title: Text(
                  data['nickname'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),

                /// 🗑️ NÚT XÓA BẠN BÈ (ĐÚNG VỊ TRÍ)
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Xóa bạn bè?'),
                        content: const Text(
                            'Hành động này không thể hoàn tác'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Xóa'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await chatService.deleteFriend(
                        currentUserId,
                        friendId,
                      );
                    }
                  },
                ),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        receiverEmail: data['email'],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),

      /// 🔹 NÚT THÊM BẠN
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFriendDialog(context),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  /// 🔹 DIALOG KẾT BẠN
  void _showAddFriendDialog(BuildContext context) {
    final controller = TextEditingController();
    final friendService = FriendService();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kết bạn bằng email'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nhập email bạn bè',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await friendService.addFriendByEmail(
                  controller.text.trim(),
                );
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Đã gửi lời mời kết bạn')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }
}
