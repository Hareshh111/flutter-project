import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class BookProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Book> _availableBooks = [];
  List<Book> _myBooks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Book> get availableBooks => _availableBooks;
  List<Book> get myBooks => _myBooks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void listenToAvailableBooks() {
    _db.collection('books').where('status', isEqualTo: 'available').orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _availableBooks = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return Book.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Books load error: $e';
      notifyListeners();
    });
  }

  void listenToMyBooks(String userId) {
    _db.collection('books').where('ownerId', isEqualTo: userId).orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _myBooks = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return Book.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'My books load error: $e';
      notifyListeners();
    });
  }

  Future<void> addBook({required String title, required String author, required String description, required double price, required BookType type, required String ownerId, required String ownerName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final book = Book(id: '', title: title, author: author, description: description, price: price, type: type, status: BookStatus.available, ownerId: ownerId, ownerName: ownerName, createdAt: DateTime.now());
      await _db.collection('books').add(book.toJson());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
