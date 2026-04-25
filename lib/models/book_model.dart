class Book {
  final String id;
  final String title;
  final String author;
  final int? year;
  final String? genre;
  final String? description;
  final String? coverImage;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.year,
    this.genre,
    this.description,
    this.coverImage,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Tanpa Judul',
      author: json['author'] ?? 'Tanpa Penulis',
      year: json['year'],
      genre: json['genre'],
      description: json['description'],
      coverImage: json['coverImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'year': year,
      'genre': genre,
      'description': description,
      'coverImage': coverImage,
    };
  }
}