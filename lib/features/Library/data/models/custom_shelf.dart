import 'package:equatable/equatable.dart';

/// A user-named shelf («أقرأها في رمضان», «شغل»…). Books reference shelves
/// by [id] so renaming never touches book records.
class CustomShelf extends Equatable {
  const CustomShelf({required this.id, required this.name});

  final String id;
  final String name;

  factory CustomShelf.fromJson(Map<String, dynamic> json) => CustomShelf(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name};

  CustomShelf copyWith({String? name}) =>
      CustomShelf(id: id, name: name ?? this.name);

  @override
  List<Object?> get props => <Object?>[id, name];
}
