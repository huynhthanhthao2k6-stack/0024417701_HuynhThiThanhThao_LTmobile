import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;

  // Stream theo dõi trạng thái đăng nhập tự động
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đăng ký tài khoản + tạo hồ sơ ở /users/{uid}
  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (res.user != null) {
        await res.user!.updateDisplayName(fullName);
        UserModel newUser = UserModel(
          id: res.user!.uid,
          fullName: fullName,
          email: email,
          phone: phone,
          role: 'User',
          status: 'Active',
          createdAt: DateTime.now().toIso8601String(),
        );
        await _dbRef.child('users/${res.user!.uid}').set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập + kiểm tra tài khoản có bị Blocked hay không
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential res = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (res.user != null) {
        final snapshot = await _dbRef.child('users/${res.user!.uid}').get();
        if (snapshot.exists) {
          final userModel = UserModel.fromSnapshot(snapshot);
          if (userModel.status == 'Blocked') {
            await _auth.signOut();
            throw FirebaseAuthException(
              code: 'user-disabled',
              message: 'Tài khoản của bạn đã bị quản trị viên khóa.',
            );
          }
        }
      }
      return res;
    } catch (e) {
      rethrow;
    }
  }

  // Quên mật khẩu
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Cập nhật thông tin cá nhân (tên + sđt)
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    await _auth.currentUser?.updateDisplayName(fullName);
    await _dbRef.child('users/$uid').update({
      'fullName': fullName,
      'phone': phone,
    });
  }

  // Đổi mật khẩu
  Future<void> changePassword(String newPassword) async {
    if (_auth.currentUser != null) {
      await _auth.currentUser!.updatePassword(newPassword);
    }
  }

  // Lắng nghe hồ sơ 1 user theo thời gian thực
  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;
      return UserModel.fromSnapshot(event.snapshot);
    });
  }

  // Lắng nghe toàn bộ danh sách user theo thời gian thực (cho Admin)
  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      List<UserModel> usersList = [];
      if (event.snapshot.value != null) {
        final dataMap = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key);
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
      }
      return usersList;
    });
  }

  // Khóa / Mở khóa tài khoản
  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  // Đổi vai trò (User <-> Admin)
  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  // Xóa hồ sơ user khỏi Realtime Database
  Future<void> deleteUserRecord(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }

  // Hàm dịch mã lỗi Firebase Auth sang tiếng Việt
  static String getErrorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'weak-password':
          return 'Mật khẩu quá yếu (cần ít nhất 6 ký tự).';
        case 'email-already-in-use':
          return 'Email này đã được đăng ký trước đó.';
        case 'user-not-found':
          return 'Không tìm thấy tài khoản với email này.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email hoặc mật khẩu không chính xác.';
        case 'invalid-email':
          return 'Định dạng email không hợp lệ.';
        case 'user-disabled':
          return e.message ?? 'Tài khoản đã bị khóa.';
        case 'requires-recent-login':
          return 'Vui lòng đăng xuất và đăng nhập lại để đổi mật khẩu.';
        default:
          return 'Lỗi xác thực (${e.code}): ${e.message}';
      }
    }
    return 'Đã xảy ra lỗi: $e';
  }
}
