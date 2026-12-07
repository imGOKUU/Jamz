import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Native Google sign-in. Not yet linked to a backend session, since the API
/// has no Google endpoint; it only returns the Google account.
class GoogleAuthDataSource {
  GoogleAuthDataSource([GoogleSignIn? googleSignIn])
      : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  Future<void> _ensureInitialized() {
    return _initialization ??= _googleSignIn.initialize(clientId: null);
  }

  /// Returns the signed-in account, or null if sign-in failed or was cancelled.
  Future<GoogleSignInAccount?> signIn() async {
    try {
      await _ensureInitialized();
      final GoogleSignInAccount user = await _googleSignIn.authenticate();
      debugPrint('name : ${user.displayName}');
      return user;
    } catch (e) {
      debugPrint('Google sign in failed : $e');
      return null;
    }
  }
}
