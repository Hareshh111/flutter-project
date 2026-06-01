import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class BookProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Book> _allBooks = [];
  final bool _isLoading = false;
  String? _errorMessage;

  List<Book> get allBooks => _allBooks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void listenToAllBooks() {
    _db.collection('books').orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _allBooks = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return Book.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Books load error: $e';
      notifyListeners();
    });
  }

  Future<void> updateBookStatus(String bookId, BookStatus newStatus) async {
    try {
      await _db.collection('books').doc(bookId).update({'status': newStatus.name});
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      await _db.collection('books').doc(bookId).delete();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
