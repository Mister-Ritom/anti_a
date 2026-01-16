import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'analytics_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final AnalyticsService _analyticsService;

  AuthService(this._analyticsService);

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // Sign In Anonymously
  Future<User?> signInAnonymously() async {
    try {
      final result = await _auth.signInAnonymously();
      if (result.user != null) {
        await _analyticsService.logLogin('anonymous');
      }
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign In with Google
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _auth.signInWithCredential(credential);
      if (result.user != null) {
        await _analyticsService.logLogin('google');
      }
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign In with Email/Password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      if (result.user != null) {
        await _analyticsService.logLogin('email');
      }
      return result.user;
    } catch (e) {
      rethrow;
    }
  }
  
  // Sign Up with Email/Password
  Future<User?> signUpWithEmail(String email, String password) async {
    try {
       final result = await _auth.createUserWithEmailAndPassword(
         email: email,
         password: password
       );
       if (result.user != null) {
         await _analyticsService.logLogin('email_signup');
       }
       return result.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
