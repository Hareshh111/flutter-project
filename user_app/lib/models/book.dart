enum BookType { sale, swap, both }
enum BookStatus { available, pending, completed, rejected }

class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final double price;
  final BookType type;
  final BookStatus status;
  final String ownerId;
  final String ownerName;
  final DateTime createdAt;

  Book({required this.id, required this.title, required this.author, required this.description, required this.price, required this.type, required this.status, required this.ownerId, required this.ownerName, required this.createdAt});

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      type: BookType.values.firstWhere((e) => e.name == json['type'], orElse: () => BookType.sale),
      status: BookStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => BookStatus.available),
      ownerId: json['ownerId'] ?? '',
      ownerName: json['ownerName'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'author': author, 'description': description, 'price': price, 'type': type.name, 'status': status.name, 'ownerId': ownerId, 'ownerName': ownerName, 'createdAt': createdAt.toIso8601String()};
  }
}
