class Category {
  final int id;
  final String name;

  Category({
    required this.id,
    required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
    );
  }
}



// models/author_model.dart
class Author {
  final int id;
  final String name;

  Author({
    required this.id,
    required this.name});

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      id: json['id'],
      name: json['name'],
    );
  }
}



class Section {
  final int id;
  final String name;

  Section({
    required this.id,
    required this.name});

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'],
      name: json['name'],
    );
  }
}




class Book {
  final int id;
  final String title;
  final String? coverUrl;

  Book({required this.id, required this.title, this.coverUrl});

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
    );
  }
}

class RecentlyAddBook {
  final int id;
  final String title;
  final String imageUrl;

  RecentlyAddBook({
    required this.id,
    required this.title,
    required this.imageUrl,
  });

  factory RecentlyAddBook.fromJson(Map<String, dynamic> json) {
    return RecentlyAddBook(
      id: json['id'],
      title: json['title'],
      imageUrl: json['cover_url'],
    );
  }
}

class HighestRatedBook {
  final int id;
  final String title;
  final String coverUrl;
  final double averageRating;

  HighestRatedBook({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.averageRating,
  });

  factory HighestRatedBook.fromJson(Map<String, dynamic> json) {
    return HighestRatedBook(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
      averageRating: (json['average_rating'] as num).toDouble(),
    );
  }
}
