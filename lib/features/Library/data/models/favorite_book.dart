import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/image_links.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:equatable/equatable.dart';

/// Where a saved book stands on the owner's shelf.
enum BookStatus {
  shelf,
  reading,
  finished;

  static BookStatus fromName(String? name) => BookStatus.values.firstWhere(
    (status) => status.name == name,
    orElse: () => BookStatus.shelf,
  );
}

/// Minimal, offline-renderable copy of a book kept in رفّي.
class FavoriteBook extends Equatable {
  const FavoriteBook({
    required this.id,
    required this.title,
    this.author,
    this.thumbnail,
    this.previewLink,
    this.category,
    this.status = BookStatus.shelf,
  });

  final String id;
  final String title;
  final String? author;
  final String? thumbnail;
  final String? previewLink;
  final String? category;
  final BookStatus status;

  factory FavoriteBook.fromBook(BookModel book) {
    final info = book.volumeInfo;
    final authors = info.authors;
    final categories = info.categories;
    return FavoriteBook(
      id: book.id ?? info.title ?? '',
      title: info.title ?? '',
      author: (authors != null && authors.isNotEmpty)
          ? authors.first.toString()
          : null,
      thumbnail: info.imageLinks?.thumbnail,
      previewLink: info.previewLink,
      category: (categories != null && categories.isNotEmpty)
          ? categories.first
          : null,
    );
  }

  factory FavoriteBook.fromJson(Map<String, dynamic> json) => FavoriteBook(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    author: json['author'] as String?,
    thumbnail: json['thumbnail'] as String?,
    previewLink: json['previewLink'] as String?,
    category: json['category'] as String?,
    status: BookStatus.fromName(json['status'] as String?),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'author': author,
    'thumbnail': thumbnail,
    'previewLink': previewLink,
    'category': category,
    'status': status.name,
  };

  FavoriteBook copyWith({BookStatus? status}) => FavoriteBook(
    id: id,
    title: title,
    author: author,
    thumbnail: thumbnail,
    previewLink: previewLink,
    category: category,
    status: status ?? this.status,
  );

  /// Rebuilds a [BookModel] so the details screen can open from رفّي.
  /// Fields that were never stored stay null and are simply not shown.
  BookModel toBookModel() => BookModel(
    id: id,
    volumeInfo: VolumeInfo(
      title: title,
      authors: author == null ? null : <String>[author!],
      categories: category == null ? null : <String>[category!],
      imageLinks: thumbnail == null
          ? null
          : ImageLinks(smallThumbnail: thumbnail, thumbnail: thumbnail),
      previewLink: previewLink,
    ),
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    author,
    thumbnail,
    previewLink,
    category,
    status,
  ];
}
