import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  late GoogleSignIn? _googleSignIn;
  late firebase_auth.FirebaseAuth? _firebaseAuth;
  late SharedPreferences _prefs;
  User? _currentUser;

  AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Initialize GoogleSignIn only for non-web platforms
    if (!kIsWeb) {
      _googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
      );
      _firebaseAuth = firebase_auth.FirebaseAuth.instance;
    }
    
    await _loadUserFromStorage();
  }

  Future<User?> signInWithGoogle() async {

    try {
      if (kIsWeb) {
        throw Exception('Google Sign-In web requires Firebase setup. Please use web config.');
      }
      
      print('[AuthService] Starting Google Sign-In...');

      // Trigger Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();

      if (googleUser == null) {
        print('[AuthService] User cancelled sign-in');
        return null;
      }

      print('[AuthService] Google user signed in: ${googleUser.email}');

      // Get authentication credentials (mobile/desktop only)
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print('[AuthService] Got Google authentication');

      // Create Firebase credential from Google tokens
      final firebase_auth.OAuthCredential credential =
          firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('[AuthService] Firebase credential created');

      // Sign in to Firebase with the credential
      final firebase_auth.UserCredential userCredential =
          await _firebaseAuth!.signInWithCredential(credential);

      final firebase_auth.User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw Exception('Firebase user is null after sign in');
      }

      print('[AuthService] Firebase auth successful: ${firebaseUser.email}');

      // Create user object
      final User user = User(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? googleUser.email,
        displayName: firebaseUser.displayName ?? googleUser.displayName,
        photoUrl: firebaseUser.photoURL ?? googleUser.photoUrl,
      );

      // Save user data locally
      await _saveUserToStorage(user);
      _currentUser = user;

      print('[AuthService] User saved successfully');
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('[AuthService] Firebase Auth Error [${e.code}]: ${e.message}');
      throw Exception('Firebase Auth Error [${e.code}]: ${e.message}');
    } on PlatformException catch (e) {
      print('[AuthService] Google Sign-In Platform Error [${e.code}]: ${e.message}');
      throw Exception('Google Sign-In Error [${e.code}]: ${e.message}');
    } catch (e) {
      print('[AuthService] ERROR signing in with Google: $e');
      print('[AuthService] Error type: ${e.runtimeType}');
      throw Exception('Google Sign-In Error: $e');
    }
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb && _googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      if (!kIsWeb && _firebaseAuth != null) {
        await _firebaseAuth!.signOut();
      }
      await _prefs.remove('user_data');
      _currentUser = null;
      print('[AuthService] Sign out successful');
    } catch (e) {
      print('[AuthService] Error signing out: $e');
    }
  }

  User? getCurrentUser() {
    return _currentUser;
  }

  bool isLoggedIn() {
    return _currentUser != null;
  }

  Future<void> _saveUserToStorage(User user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await _prefs.setString('user_data', userJson);
    } catch (e) {
      print('[AuthService] Error saving user to storage: $e');
    }
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final userDataString = _prefs.getString('user_data');
      if (userDataString != null) {
        final userJson = jsonDecode(userDataString);
        _currentUser = User.fromJson(userJson);
        print('[AuthService] User loaded from storage');
      }
    } catch (e) {
      print('[AuthService] Error loading user from storage: $e');
    }
  }
}


