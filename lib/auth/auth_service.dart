import 'package:firebase_auth/firebase_auth.dart';

/// What the auth screens need. A fake implements it in tests.
abstract class AuthService {
  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  String? get currentEmail;
  Stream<bool> get signedIn;
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  @override
  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<bool> get signedIn =>
      _auth.authStateChanges().map((User? user) => user != null);
}

class FakeAuthService implements AuthService {
  FakeAuthService({this.failWith});

  /// A FirebaseAuthException code to throw, for testing the error path.
  final String? failWith;
  final List<String> created = <String>[];
  String? _email;

  @override
  Future<void> signUp(String email, String password) async {
    final String? code = failWith;
    if (code != null) throw FirebaseAuthException(code: code);
    created.add(email);
    _email = email;
  }

  @override
  Future<void> signIn(String email, String password) async {
    final String? code = failWith;
    if (code != null) throw FirebaseAuthException(code: code);
    _email = email;
  }

  @override
  Future<void> signOut() async => _email = null;

  @override
  String? get currentEmail => _email;

  @override
  Stream<bool> get signedIn => Stream<bool>.value(_email != null);
}
