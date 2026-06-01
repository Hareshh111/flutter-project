import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<ChatMessage> _messages = [];
  bool _isSending = false;
  String? _errorMessage;

  List<ChatMessage> get messages => _messages;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  void listenToChat(String chatId) {
    _db.collection('chats').doc(chatId).collection('messages').orderBy('sentAt', descending: false).snapshots().listen((snap) {
      _messages = snap.docs.map((doc) { final json = doc.data(); json['id'] = doc.id; return ChatMessage.fromJson(json); }).toList();
      notifyListeners();
    }).onError((e, _) {
      _errorMessage = 'Chat load error: $e';
      notifyListeners();
    });
  }

  Future<void> sendMessage({required String chatId, required String senderId, required String senderName, required String text}) async {
    if (text.trim().isEmpty) return;
    _isSending = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final message = ChatMessage(id: '', senderId: senderId, senderName: senderName, text: text.trim(), sentAt: DateTime.now());
      await _db.collection('chats').doc(chatId).collection('messages').add(message.toJson());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages = [];
    notifyListeners();
  }
}
