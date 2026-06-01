import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/swap_request.dart';
import '../models/book.dart';

class RequestProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<SwapRequest> _allRequests = [];
  final bool _isLoading = false;
  String? _errorMessage;

  List<SwapRequest> get allRequests => _allRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get pendingCount => _allRequests.where((r) => r.status == RequestStatus.pending).length;

  void listenToAllRequests() {
    _db.collection('requests').orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _allRequests = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return SwapRequest.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Requests load error: $e';
      notifyListeners();
    });
  }

  Future<void> approveRequest(String requestId, String bookId) async {
    try {
      final batch = _db.batch();
      batch.update(_db.collection('requests').doc(requestId), {'status': RequestStatus.approved.name});
      batch.update(_db.collection('books').doc(bookId), {'status': BookStatus.completed.name});
      await batch.commit();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> rejectRequest(String requestId) async {
    try {
      await _db.collection('requests').doc(requestId).update({'status': RequestStatus.rejected.name});
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
