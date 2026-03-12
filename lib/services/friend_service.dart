import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  /// Thêm bạn bằng email
  Future<void> addFriendByEmail(String email) async {
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw Exception('Không tìm thấy người dùng');
    }

    final friendDoc = userQuery.docs.first;
    final friendUid = friendDoc.id;
    final friendData = friendDoc.data();

    // Không cho tự kết bạn
    if (friendUid == uid) {
      throw Exception('Không thể tự kết bạn');
    }

    final myRef =
        _firestore.collection('users').doc(uid).collection('friends');
    final friendRef =
        _firestore.collection('users').doc(friendUid).collection('friends');

    // Lưu cho cả 2 phía
    await myRef.doc(friendUid).set({
      'email': friendData['email'],
      'nickname': friendData['nickname'],
      'addedAt': FieldValue.serverTimestamp(),
    });

    final myUser =
        await _firestore.collection('users').doc(uid).get();

    await friendRef.doc(uid).set({
      'email': myUser['email'],
      'nickname': myUser['nickname'],
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Xóa bạn
  Future<void> removeFriend(String friendUid) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('friends')
        .doc(friendUid)
        .delete();

    await _firestore
        .collection('users')
        .doc(friendUid)
        .collection('friends')
        .doc(uid)
        .delete();
  }

  /// Lấy danh sách bạn bè
  Stream<QuerySnapshot> getFriends() {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('friends')
        .orderBy('addedAt', descending: true)
        .snapshots();
  }
}
