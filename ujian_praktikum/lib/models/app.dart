class Book {
  final int id;
  final String title;
  final String author;
  bool isRead;
  final double latitude;
  final double longitude;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.isRead = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      // Jika dari API jsonplaceholder (ada userId, belum ada author)
      author: json['author'] ?? 'Penulis Demo ${json['userId'] ?? 1}',
      isRead: json['isRead'] ?? false,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isRead': isRead,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
