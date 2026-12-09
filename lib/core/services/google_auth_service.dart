import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Exception thrown when Google Sign-In or Firebase credential exchange fails.
class GoogleAuthException implements Exception {
  const GoogleAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authenticated Google + Firebase user payload returned by [GoogleAuthService].
class GoogleAuthResult {
  const GoogleAuthResult({
    required this.user,
    required this.idToken,
  });

  final Map<String, dynamic> user;
  final String idToken;
}

/// Handles Google Sign-In and Firebase Authentication across Android, iOS, and Web.
class GoogleAuthService {
  GoogleAuthService._();

  static const String webClientId =
      '806081485924-m1mvc4iqam029p4q7ng70rus3fo4makl.apps.googleusercontent.com';
  static const String iosClientId =
      '806081485924-n12rsrtl015cbrv83dq3njhns9amd0as.apps.googleusercontent.com';

  static Future<void>? _initFuture;

  static Future<void> _ensureInitialized() {
    if (_initFuture != null) return _initFuture!;
    final future = GoogleSignIn.instance.initialize(
      clientId: (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
          ? iosClientId
          : null,
      serverClientId: kIsWeb ? null : webClientId,
    );
    _initFuture = future.catchError((Object error) {
      _initFuture = null;
      throw error;
    });
    return _initFuture!;
  }

  /// Launches the Google Sign-In flow and signs into Firebase Authentication.
  ///
  /// Returns `null` if the user cancels the sign-in flow.
  /// Throws [GoogleAuthException] on configuration or authentication errors.
  static Future<GoogleAuthResult?> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      throw const GoogleAuthException(
        'Firebase is not initialized yet. Please restart the app and try again.',
      );
    }

    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }
    return _signInWithGoogleMobile();
  }

  static Future<GoogleAuthResult?> _signInWithGoogleWeb() async {
    try {
      final provider = GoogleAuthProvider()
        ..setCustomParameters(const <String, dynamic>{'prompt': 'select_account'});
      final UserCredential credential =
          await FirebaseAuth.instance.signInWithPopup(provider);
      return await _resultFromUserCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request' ||
          e.code == 'user-cancelled') {
        return null;
      }
      throw GoogleAuthException(_friendlyFirebaseError(e));
    } catch (_) {
      throw const GoogleAuthException(
        'Google Sign-In failed on web. Please check browser popup permissions and try again.',
      );
    }
  }

  static Future<GoogleAuthResult?> _signInWithGoogleMobile() async {
    try {
      await _ensureInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const GoogleAuthException(
          'Google Sign-In is not supported on this device.',
        );
      }

      GoogleSignInAccount account;
      try {
        account = await GoogleSignIn.instance.authenticate();
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.userMismatch) {
          await GoogleSignIn.instance.signOut();
          account = await GoogleSignIn.instance.authenticate();
        } else {
          rethrow;
        }
      }

      final String? googleIdToken = account.authentication.idToken;
      if (googleIdToken == null || googleIdToken.isEmpty) {
        throw const GoogleAuthException(
          'Google Sign-In did not return an ID token. Please verify Firebase SHA-1 and OAuth setup.',
        );
      }

      final OAuthCredential oauthCredential = GoogleAuthProvider.credential(
        idToken: googleIdToken,
      );
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(oauthCredential);

      return await _resultFromUserCredential(
        userCredential,
        fallbackName: account.displayName,
        fallbackEmail: account.email,
        fallbackPhotoUrl: account.photoUrl,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw GoogleAuthException(_friendlyGoogleSignInError(e));
    } on FirebaseAuthException catch (e) {
      throw GoogleAuthException(_friendlyFirebaseError(e));
    } on GoogleAuthException {
      rethrow;
    } catch (e) {
      throw GoogleAuthException('Google Sign-In failed: $e');
    }
  }

  static Future<GoogleAuthResult> _resultFromUserCredential(
    UserCredential credential, {
    String? fallbackName,
    String? fallbackEmail,
    String? fallbackPhotoUrl,
  }) async {
    final User? firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const GoogleAuthException(
        'Unable to load user profile after Google Sign-In.',
      );
    }

    final String email = (firebaseUser.email?.trim().isNotEmpty ?? false)
        ? firebaseUser.email!.trim()
        : (fallbackEmail?.trim() ?? '');
    final String rawName = (firebaseUser.displayName?.trim().isNotEmpty ?? false)
        ? firebaseUser.displayName!.trim()
        : (fallbackName?.trim() ?? '');
    final String displayName = rawName.isNotEmpty
        ? rawName
        : (email.contains('@') ? email.split('@').first : 'Eventus User');
    final String? photoUrl = (firebaseUser.photoURL?.trim().isNotEmpty ?? false)
        ? firebaseUser.photoURL!.trim()
        : fallbackPhotoUrl?.trim();

    final String? firebaseToken = await firebaseUser.getIdToken();
    final String token = (firebaseToken != null && firebaseToken.isNotEmpty)
        ? firebaseToken
        : 'firebase-google-${firebaseUser.uid}';

    return GoogleAuthResult(
      user: <String, dynamic>{
        '_id': firebaseUser.uid,
        'uid': firebaseUser.uid,
        'name': displayName,
        'email': email,
        if (photoUrl != null && photoUrl.isNotEmpty) 'photoUrl': photoUrl,
        'provider': 'google',
      },
      idToken: token,
    );
  }

  /// Signs out from Firebase Authentication and Google Sign-In when initialized.
  static Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Best-effort Firebase sign-out
    }

    if (!kIsWeb) {
      try {
        await _ensureInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Best-effort Google Sign-In session cleanup
      }
    }
  }

  static String _friendlyGoogleSignInError(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Sign-In is not configured properly for this build. '
            'Check SHA-1 fingerprints and google-services.json.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google Sign-In prompt could not be opened right now.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Selected Google account does not match the active session. Please try again.';
      case GoogleSignInExceptionCode.canceled:
      case GoogleSignInExceptionCode.interrupted:
        return 'Google Sign-In was canceled.';
      case GoogleSignInExceptionCode.unknownError:
        final desc = error.description?.trim();
        return (desc != null && desc.isNotEmpty)
            ? desc
            : 'Google Sign-In failed. Please try again.';
    }
  }

  static String _friendlyFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'network-request-failed':
        return 'Network error while connecting to Firebase. Please check your internet connection.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'operation-not-allowed':
        return 'Google Sign-In is not enabled in Firebase Authentication.';
      default:
        final msg = error.message?.trim();
        return (msg != null && msg.isNotEmpty)
            ? msg
            : 'Firebase authentication failed (${error.code}).';
    }
  }
}
