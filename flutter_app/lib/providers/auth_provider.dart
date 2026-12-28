import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

enum DeleteAccountResult {
  success,
  requiresPassword,
  cancelled,
  failed,
}

class AuthProvider extends ChangeNotifier {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  firebase_auth.User? _currentUser;
  firebase_auth.User? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _currentUser = _auth.currentUser;
    _auth.authStateChanges().listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _setLoading(false);
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getHumanReadableError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = "Authentication failed. Please check your credentials.";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerWithEmail(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _setLoading(false);
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getHumanReadableError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = "Registration failed. Please try again.";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final credential = await _getGoogleOAuthCredential();
      if (credential == null) {
        _setLoading(false);
        return false;
      }

      await _auth.signInWithCredential(credential);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Google Sign-In failed. Please try again.";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithApple() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final isAvailable = await SignInWithApple.isAvailable();
      if (!isAvailable) {
        _errorMessage = "Sign in with Apple is not available on this device.";
        _setLoading(false);
        return false;
      }

      final appleCred = await _getAppleOAuthCredential();
      if (appleCred == null) {
        _setLoading(false);
        return false;
      }

      final userCredential = await _auth.signInWithCredential(appleCred.credential);
      final user = userCredential.user;
      if (user != null && (user.displayName == null || user.displayName!.isEmpty)) {
        final fullName = [appleCred.givenName, appleCred.familyName]
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .join(' ');
        if (fullName.isNotEmpty) {
          await user.updateDisplayName(fullName);
          await user.reload();
          _currentUser = _auth.currentUser;
        }
      }

      _setLoading(false);
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getHumanReadableError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = "Apple Sign-In failed. Please try again.";
      _setLoading(false);
      return false;
    }
  }

  Future<DeleteAccountResult> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) {
      _errorMessage = "No user is currently signed in.";
      notifyListeners();
      return DeleteAccountResult.failed;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      if (password != null && password.isNotEmpty && user.email != null) {
        final emailCred = firebase_auth.EmailAuthProvider.credential(
          email: user.email!,
          password: password,
        );
        await user.reauthenticateWithCredential(emailCred);
      }

      await user.delete();
      await _signOutGoogleQuietly();
      _setLoading(false);
      return DeleteAccountResult.success;
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        final reauthResult = await _reauthenticateAndDelete(user);
        _setLoading(false);
        return reauthResult;
      }
      _errorMessage = _getHumanReadableError(e.code);
      _setLoading(false);
      return DeleteAccountResult.failed;
    } catch (_) {
      _errorMessage = "Failed to delete account. Please try again.";
      _setLoading(false);
      return DeleteAccountResult.failed;
    }
  }

  Future<DeleteAccountResult> _reauthenticateAndDelete(firebase_auth.User user) async {
    final providers = user.providerData.map((p) => p.providerId).toSet();

    try {
      if (providers.contains('apple.com')) {
        final appleCred = await _getAppleOAuthCredential();
        if (appleCred == null) return DeleteAccountResult.cancelled;
        await user.reauthenticateWithCredential(appleCred.credential);
        await user.delete();
        await _signOutGoogleQuietly();
        return DeleteAccountResult.success;
      }

      if (providers.contains('google.com')) {
        final googleCred = await _getGoogleOAuthCredential();
        if (googleCred == null) return DeleteAccountResult.cancelled;
        await user.reauthenticateWithCredential(googleCred);
        await user.delete();
        await _signOutGoogleQuietly();
        return DeleteAccountResult.success;
      }

      if (providers.contains('password')) {
        return DeleteAccountResult.requiresPassword;
      }

      _errorMessage = "Please sign out and sign back in before deleting your account.";
      return DeleteAccountResult.failed;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getHumanReadableError(e.code);
      return DeleteAccountResult.failed;
    } catch (_) {
      _errorMessage = "Re-authentication failed. Please try again.";
      return DeleteAccountResult.failed;
    }
  }

  Future<firebase_auth.OAuthCredential?> _getGoogleOAuthCredential() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    return firebase_auth.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
  }

  Future<_AppleCredentialData?> _getAppleOAuthCredential() async {
    try {
      final rawNonce = generateNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final identityToken = appleCredential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        _errorMessage = "Apple Sign-In did not return an identity token.";
        return null;
      }

      final oauthCredential = firebase_auth.AppleAuthProvider.credentialWithIDToken(
        identityToken,
        rawNonce,
        firebase_auth.AppleFullPersonName(
          givenName: appleCredential.givenName,
          familyName: appleCredential.familyName,
        ),
      );
      return _AppleCredentialData(
        credential: oauthCredential,
        givenName: appleCredential.givenName,
        familyName: appleCredential.familyName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      _errorMessage = "Apple Sign-In failed (${e.code.name}).";
      return null;
    }
  }

  Future<void> _signOutGoogleQuietly() async {
    try {
      await _googleSignIn.disconnect();
    } catch (_) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore
      }
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (_) {
      // Ignore
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _getHumanReadableError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'Network connection error. Check your internet.';
      default:
        return 'Authentication failed ($code).';
    }
  }
}

class _AppleCredentialData {
  final firebase_auth.OAuthCredential credential;
  final String? givenName;
  final String? familyName;

  const _AppleCredentialData({
    required this.credential,
    this.givenName,
    this.familyName,
  });
}
