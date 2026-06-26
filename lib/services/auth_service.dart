import 'package:firebase_auth/firebase_auth.dart';

/// App user model mapping to Firebase User
class AppUser {
  final String name;
  final String email;
  final bool isGuest;

  const AppUser({
    required this.name,
    required this.email,
    this.isGuest = false,
  });
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(
      name: user.displayName ?? "User",
      email: user.email ?? "",
    );
  }

  /// Sign in with email and password.
  /// Returns null on success, error string on failure.
  static Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // success
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return "No account found with this email.";
        case 'wrong-password':
          return "Incorrect password.";
        case 'invalid-email':
          return "Invalid email address.";
        case 'user-disabled':
          return "This account has been disabled.";
        default:
          return e.message ?? "Authentication failed. Please try again.";
      }
    } catch (e) {
      return "An unknown error occurred.";
    }
  }

  /// Sign up with name, email, and password.
  /// Returns null on success, error string on failure.
  static Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Update the user's display name
      await credential.user?.updateDisplayName(name);
      // Wait for it to apply
      await credential.user?.reload();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return "An account with this email already exists.";
        case 'weak-password':
          return "The password is too weak.";
        case 'invalid-email':
          return "Invalid email address.";
        default:
          return e.message ?? "Registration failed. Please try again.";
      }
    } catch (e) {
      return "An unknown error occurred.";
    }
  }

  /// Sign in with Google. 
  /// Returning a mock string right now since google_sign_in package isn't fully configured
  /// (requires SHA-1 hash for Android and client ID for iOS).
  static Future<String?> signInWithGoogle() async {
    return "Google Sign-In requires SHA-1 fingerprint configuration in Firebase Console. Please use Email/Password for now.";
  }

  /// Sign out the current user.
  static Future<void> signOut() async {
    await _auth.signOut();
  }
}
