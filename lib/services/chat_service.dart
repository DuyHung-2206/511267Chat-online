import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String getChatId(String a, String b) {
    final users = [a, b]..sort();
    return '${users[0]}-${users[1]}';
  }

  Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('time', descending: true)
        .snapshots();
  }

  Future<void> sendMessage(
    String chatId,
    String sender,
    String text,
  ) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'sender': sender,
      'text': text,
      'time': FieldValue.serverTimestamp(),
    });
  }

  // ✅ CHỈ XÓA DỮ LIỆU – KHÔNG UI
  Future<void> deleteFriend(
    String currentUserId,
    String friendId,
  ) async {
    final batch = _firestore.batch();

    final ref1 = _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('friends')
        .doc(friendId);

    final ref2 = _firestore
        .collection('users')
        .doc(friendId)
        .collection('friends')
        .doc(currentUserId);

    batch.delete(ref1);
    batch.delete(ref2);

    await batch.commit();
  }
}
