import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

abstract class NewestBookState extends Equatable {
  const NewestBookState();

  @override
  List<Object?> get props => <Object?>[];
}

final class NewestBookInitial extends NewestBookState {
  const NewestBookInitial();
}

class NewestBookLoading extends NewestBookState {
  const NewestBookLoading();
}

class NewestBookSuccess extends NewestBookState {
  const NewestBookSuccess(this.books);

  final List<BookModel> books;

  @override
  List<Object?> get props => <Object?>[books];
}

class NewestBookFailure extends NewestBookState {
  const NewestBookFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
