import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> signUp({required String name, required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = UserModel(id: cred.user!.uid, name: name, email: email, isAdmin: false);
      await _db.collection('users').doc(user.id).set(user.toJson());
      await _auth.signOut();
      _successMessage = 'Account created successfully! Please sign in.';
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('email-already-in-use')) {
        _errorMessage = 'This email is already registered. Please sign in.';
      } else if (msg.contains('weak-password')) {
        _errorMessage = 'Password should be at least 6 characters.';
      } else {
        _errorMessage = 'Sign up failed. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      final json = doc.data();
      if (json == null) {
        await _auth.signOut();
        _errorMessage = 'User not found. Please sign up first.';
      } else {
        json['id'] = doc.id;
        _currentUser = UserModel.fromJson(json);
        _successMessage = 'Sign in successful!';
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('user-not-found') || msg.contains('wrong-password') || msg.contains('invalid-credential')) {
        _errorMessage = 'Invalid email or password.';
      } else {
        _errorMessage = 'Sign in failed. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> loadCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return;
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (doc.exists) {
      final json = doc.data();
      if (json != null) {
        json['id'] = doc.id;
        _currentUser = UserModel.fromJson(json);
        notifyListeners();
      }
    }
  }
}
