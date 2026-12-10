import 'package:equatable/equatable.dart';

/// One offline copy stored in the app documents directory.
class DownloadedBook extends Equatable {
  const DownloadedBook({
    required this.bookId,
    required this.title,
    required this.format,
    required this.filePath,
    required this.sizeBytes,
    required this.downloadedAt,
    this.author,
    this.thumbnail,
  });

  final String bookId;
  final String title;
  final String? author;
  final String? thumbnail;

  /// 'epub' or 'pdf'.
  final String format;
  final String filePath;
  final int sizeBytes;
  final DateTime downloadedAt;

  factory DownloadedBook.fromJson(Map<String, dynamic> json) => DownloadedBook(
    bookId: json['bookId'] as String? ?? '',
    title: json['title'] as String? ?? '',
    author: json['author'] as String?,
    thumbnail: json['thumbnail'] as String?,
    format: json['format'] as String? ?? '',
    filePath: json['filePath'] as String? ?? '',
    sizeBytes: json['sizeBytes'] as int? ?? 0,
    downloadedAt:
        DateTime.tryParse(json['downloadedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'bookId': bookId,
    'title': title,
    'author': author,
    'thumbnail': thumbnail,
    'format': format,
    'filePath': filePath,
    'sizeBytes': sizeBytes,
    'downloadedAt': downloadedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => <Object?>[
    bookId,
    title,
    author,
    thumbnail,
    format,
    filePath,
    sizeBytes,
    downloadedAt,
  ];
}
