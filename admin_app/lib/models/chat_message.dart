class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;

  ChatMessage({required this.id, required this.senderId, required this.senderName, required this.text, required this.sentAt});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(id: json['id'] ?? '', senderId: json['senderId'] ?? '', senderName: json['senderName'] ?? '', text: json['text'] ?? '', sentAt: json['sentAt'] != null ? DateTime.parse(json['sentAt']) : DateTime.now());
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'senderId': senderId, 'senderName': senderName, 'text': text, 'sentAt': sentAt.toIso8601String()};
  }
}
