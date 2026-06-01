import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/swap_request.dart';

class RequestProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<SwapRequest> _sentRequests = [];
  List<SwapRequest> _receivedRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SwapRequest> get sentRequests => _sentRequests;
  List<SwapRequest> get receivedRequests => _receivedRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void listenToSentRequests(String userId) {
    _db.collection('requests').where('requesterId', isEqualTo: userId).orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _sentRequests = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return SwapRequest.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Sent requests error: $e';
      notifyListeners();
    });
  }

  void listenToReceivedRequests(String ownerId) {
    _db.collection('requests').where('ownerId', isEqualTo: ownerId).orderBy('createdAt', descending: true).snapshots().listen((snap) {
      _receivedRequests = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return SwapRequest.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Received requests error: $e';
      notifyListeners();
    });
  }

  Future<void> sendRequest({required String bookId, required String bookTitle, required String requesterId, required String requesterName, required String ownerId, required RequestType type}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final request = SwapRequest(id: '', bookId: bookId, bookTitle: bookTitle, requesterId: requesterId, requesterName: requesterName, ownerId: ownerId, type: type, status: RequestStatus.pending, createdAt: DateTime.now());
      await _db.collection('requests').add(request.toJson());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
