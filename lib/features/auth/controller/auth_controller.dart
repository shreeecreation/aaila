import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.read(authServiceProvider).authState,
);

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  String? _verificationId;

  // 🔄 Auth state stream
  Stream<User?> get authState => _auth.authStateChanges();

  Future<dynamic> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    await googleSignIn.signOut();
    final googleUser = await googleSignIn.signIn();

    final googleAuth = await googleUser!.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    final credential = GoogleAuthProvider.credential(
      accessToken: accessToken,
      idToken: idToken,
    );
    try {
      print('Signing in with Google...');

      await FirebaseAuth.instance.signInWithCredential(credential).then((
        value,
      ) {
        return value;
      });
      saveUserToFirestore(FirebaseAuth.instance.currentUser!);
    } catch (e) {
      print('Google sign-in failed: $e');
      return null;
    }
  }
Future<void> saveUserToFirestore(User user) async {
  final usersRef = FirebaseFirestore.instance.collection('users');

  final fcmToken = await FirebaseMessaging.instance.getToken();

  await usersRef.doc(user.uid).set({
    'uid': user.uid,
    'email': user.email,
    'name': user.displayName,
    'photoUrl': user.photoURL,
    'provider': 'google',
    'updatedAt': FieldValue.serverTimestamp(),

    if (fcmToken != null)
      'tokens': FieldValue.arrayUnion([fcmToken]),
  }, SetOptions(merge: true));
}

  // 📱 Phone Sign-In: Send OTP
  Future<void> signInWithPhoneNumber(String phoneNumber) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        print("Phone verification failed: ${e.message}");
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        print("OTP sent!");
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  // ✅ Verify OTP
  Future<UserCredential?> verifyOTP(String smsCode) async {
    if (_verificationId == null) return null;

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      print('OTP verification failed: $e');
      return null;
    }
  }

  // 🚪 Logout
  Future<void> signOut() async {
    // await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // 🙋‍♂️ Current user
  User? get currentUser => _auth.currentUser;
}
