/// ISBN-10 / ISBN-13 normalization and checksum validation (pure, tested).
abstract final class Isbn {
  /// Strips hyphens/spaces and uppercases the check digit. Returns null
  /// when the shape is not ISBN-like at all.
  static String? normalize(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    if (cleaned.length == 10 && RegExp(r'^\d{9}[\dX]$').hasMatch(cleaned)) {
      return cleaned;
    }
    if (cleaned.length == 13 && RegExp(r'^\d{13}$').hasMatch(cleaned)) {
      return cleaned;
    }
    return null;
  }

  /// True only for a well-shaped ISBN whose checksum verifies.
  static bool isValid(String raw) {
    final isbn = normalize(raw);
    if (isbn == null) return false;
    return isbn.length == 10 ? _valid10(isbn) : _valid13(isbn);
  }

  static bool _valid10(String isbn) {
    var sum = 0;
    for (var i = 0; i < 10; i++) {
      final digit = isbn[i] == 'X' ? 10 : int.parse(isbn[i]);
      sum += digit * (10 - i);
    }
    return sum % 11 == 0;
  }

  static bool _valid13(String isbn) {
    var sum = 0;
    for (var i = 0; i < 13; i++) {
      final digit = int.parse(isbn[i]);
      sum += i.isEven ? digit : digit * 3;
    }
    return sum % 10 == 0;
  }
}
