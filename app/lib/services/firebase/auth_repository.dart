import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Anonymous-first auth, per the "Auth: anonymous-first" decision in
/// docs/03-tech-architecture.md — every install gets a working, progress-
/// tracking identity via [ensureSignedIn] with zero signup friction, then
/// [linkWithGoogle]/[linkWithEmail] upgrade that same uid to a durable
/// credential later (at a natural moment, not on first launch) without
/// losing whatever progress was already written under it.
///
/// Not wired into the app yet — see README.md in this directory for why,
/// and what "wiring it in" involves once a real Firebase project exists.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  bool _googleSignInInitialized = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> ensureSignedIn() async {
    final existing = _auth.currentUser;
    if (existing != null) return existing;
    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }

  Future<User> linkWithGoogle() async {
    await _ensureGoogleSignInInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _linkOrSignIn(credential);
  }

  Future<User> linkWithEmail(String email, String password) {
    final credential =
        EmailAuthProvider.credential(email: email, password: password);
    return _linkOrSignIn(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleSignInInitialized) {
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) return;
    // clientId/serverClientId: on Android this is normally read from
    // google-services.json automatically; some setups still need
    // serverClientId passed explicitly to get a Firebase-usable ID token —
    // see FlutterFire's Google Sign-In guide when wiring this up for real.
    await GoogleSignIn.instance.initialize();
    _googleSignInInitialized = true;
  }

  /// Links [credential] onto the current (presumably anonymous) session so
  /// its uid — and everything already written under it in Firestore —
  /// carries over. Falls back to a plain sign-in only when the credential
  /// already belongs to a *different*, existing account, in which case
  /// there's no anonymous progress worth preserving over the real one.
  Future<User> _linkOrSignIn(AuthCredential credential) async {
    final current = _auth.currentUser;
    if (current != null && current.isAnonymous) {
      try {
        final result = await current.linkWithCredential(credential);
        return result.user!;
      } on FirebaseAuthException catch (e) {
        final ownedByAnotherAccount = e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use';
        if (!ownedByAnotherAccount) rethrow;
      }
    }
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }
}
