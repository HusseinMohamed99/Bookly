import 'package:equatable/equatable.dart';

/// A user-named shelf («أقرأها في رمضان», «شغل»…). Books reference shelves
/// by [id] so renaming never touches book records.
class CustomShelf extends Equatable {
  const CustomShelf({required this.id, required this.name, this.updatedAt});

  final String id;
  final String name;

  /// Last local change; cloud sync merges last-write-wins on this.
  final DateTime? updatedAt;

  factory CustomShelf.fromJson(Map<String, dynamic> json) => CustomShelf(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  CustomShelf copyWith({String? name, DateTime? updatedAt}) => CustomShelf(
    id: id,
    name: name ?? this.name,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => <Object?>[id, name, updatedAt];
}
