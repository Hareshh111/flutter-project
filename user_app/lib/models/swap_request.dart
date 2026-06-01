enum RequestType { swap, buy }
enum RequestStatus { pending, approved, rejected }

class SwapRequest {
  final String id;
  final String bookId;
  final String bookTitle;
  final String requesterId;
  final String requesterName;
  final String ownerId;
  final RequestType type;
  final RequestStatus status;
  final DateTime createdAt;

  SwapRequest({required this.id, required this.bookId, required this.bookTitle, required this.requesterId, required this.requesterName, required this.ownerId, required this.type, required this.status, required this.createdAt});

  factory SwapRequest.fromJson(Map<String, dynamic> json) {
    return SwapRequest(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      bookTitle: json['bookTitle'] ?? '',
      requesterId: json['requesterId'] ?? '',
      requesterName: json['requesterName'] ?? '',
      ownerId: json['ownerId'] ?? '',
      type: RequestType.values.firstWhere((e) => e.name == json['type'], orElse: () => RequestType.swap),
      status: RequestStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => RequestStatus.pending),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'bookId': bookId, 'bookTitle': bookTitle, 'requesterId': requesterId, 'requesterName': requesterName, 'ownerId': ownerId, 'type': type.name, 'status': status.name, 'createdAt': createdAt.toIso8601String()};
  }
}
