import 'package:firebase_auth/firebase_auth.dart';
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
        print('Google sign-in successful: ${value.user?.email}');
        return value;
      });
    } catch (e) {
      print('Google sign-in failed: $e');
      return null;
    }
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
