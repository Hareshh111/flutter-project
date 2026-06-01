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
        _errorMessage = 'Invalid admin credentials.';
      } else {
        json['id'] = doc.id;
        final user = UserModel.fromJson(json);
        if (!user.isAdmin) {
          await _auth.signOut();
          _errorMessage = 'Invalid admin credentials.';
        } else {
          _currentUser = user;
          _successMessage = 'Sign in successful!';
        }
      }
    } catch (e) {
      _errorMessage = 'Invalid admin credentials.';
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
        final user = UserModel.fromJson(json);
        if (!user.isAdmin) {
          await _auth.signOut();
        } else {
          _currentUser = user;
          notifyListeners();
        }
      }
    }
  }
}
