import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/user_model.dart';

class UserRepository {
  final _db = FirebaseFirestore.instance.collection('users');

  Stream<List<UserModel>> getUsersStream() {
    return _db.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> toggleStatus(String userId, bool isActive) async {
    await _db.doc(userId).update({'isActive': isActive});
  }

  Future<void> addUser(UserModel user) async {
    await _db.add(user.toMap());
  }

  /// ✅ Add this delete method
  Future<void> deleteUser(String userId) async {
    await _db.doc(userId).delete();
  }
}

