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

int _clampRating(int rating) => rating < 0 ? 0 : (rating > 5 ? 5 : rating);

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
    this.pageCount,
    this.progressPage = 0,
    this.note,
    this.personalRating = 0,
    this.shelfIds = const <String>[],
    this.finishedAt,
    this.lastOpenedAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? author;
  final String? thumbnail;
  final String? previewLink;
  final String? category;
  final BookStatus status;

  /// Real page count from the API when known; progress percent is only
  /// shown against this, never an invented total.
  final int? pageCount;

  /// Last page the owner reached (0 = not started).
  final int progressPage;

  /// Owner's own note and 0–5 personal rating (0 = unrated). Personal
  /// only — never presented as a public/book rating.
  final String? note;
  final int personalRating;

  /// Custom shelves this book stands on.
  final List<String> shelfIds;

  final DateTime? finishedAt;
  final DateTime? lastOpenedAt;

  /// Last local change; cloud sync merges last-write-wins on this.
  final DateTime? updatedAt;

  double? get progressFraction {
    final total = pageCount;
    if (total == null || total <= 0) {
      return null;
    }
    return (progressPage / total).clamp(0.0, 1.0);
  }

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
      pageCount: info.pageCount,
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
    pageCount: json['pageCount'] as int?,
    progressPage: json['progressPage'] as int? ?? 0,
    note: json['note'] as String?,
    personalRating: _clampRating(json['personalRating'] as int? ?? 0),
    shelfIds: (json['shelfIds'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>()
        .toList(),
    finishedAt: DateTime.tryParse(json['finishedAt'] as String? ?? ''),
    lastOpenedAt: DateTime.tryParse(json['lastOpenedAt'] as String? ?? ''),
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'author': author,
    'thumbnail': thumbnail,
    'previewLink': previewLink,
    'category': category,
    'status': status.name,
    'pageCount': pageCount,
    'progressPage': progressPage,
    'note': note,
    'personalRating': personalRating,
    'shelfIds': shelfIds,
    'finishedAt': finishedAt?.toIso8601String(),
    'lastOpenedAt': lastOpenedAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  FavoriteBook copyWith({
    BookStatus? status,
    int? pageCount,
    int? progressPage,
    String? note,
    bool clearNote = false,
    int? personalRating,
    List<String>? shelfIds,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
    DateTime? lastOpenedAt,
    DateTime? updatedAt,
  }) => FavoriteBook(
    id: id,
    title: title,
    author: author,
    thumbnail: thumbnail,
    previewLink: previewLink,
    category: category,
    status: status ?? this.status,
    pageCount: pageCount ?? this.pageCount,
    progressPage: progressPage ?? this.progressPage,
    note: clearNote ? null : (note ?? this.note),
    personalRating: personalRating ?? this.personalRating,
    shelfIds: shelfIds ?? this.shelfIds,
    finishedAt: clearFinishedAt ? null : (finishedAt ?? this.finishedAt),
    lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    updatedAt: updatedAt ?? this.updatedAt,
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
      pageCount: pageCount,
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
    pageCount,
    progressPage,
    note,
    personalRating,
    shelfIds,
    finishedAt,
    lastOpenedAt,
    updatedAt,
  ];
}
