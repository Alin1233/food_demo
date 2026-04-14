import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:food_demo/utils/debug_logger.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check current user
  User? get currentUser => _auth.currentUser;

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    final logger = DebugLogger();
    try {
      logger.info("Triggering Google Sign-In flow...");
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        logger.info("Google Sign-In aborted by the user.");
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      logger.logRequest(
        "Firebase Auth", 
        "signInWithCredential", 
        body: "Google User: ${googleUser.email}"
      );

      // Once signed in, return the UserCredential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      logger.logResponse(200, "Successfully signed in: ${userCredential.user?.email}");
      return userCredential;
    } catch (e) {
      logger.logError("Google Sign-In Error: $e");
      return null;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    final logger = DebugLogger();
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      logger.info("Successfully signed out.");
    } catch (e) {
      logger.logError("Sign-Out Error: $e");
    }
  }
}
