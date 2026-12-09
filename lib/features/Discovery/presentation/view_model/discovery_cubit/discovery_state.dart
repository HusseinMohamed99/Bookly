import 'package:equatable/equatable.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';

abstract class DiscoveryState extends Equatable {
  const DiscoveryState();

  @override
  List<Object?> get props => <Object?>[];
}

class DiscoveryInitial extends DiscoveryState {
  const DiscoveryInitial();
}

class DiscoveryLoading extends DiscoveryState {
  const DiscoveryLoading();
}

class DiscoveryLoaded extends DiscoveryState {
  const DiscoveryLoaded(this.books);

  final List<BookModel> books;

  @override
  List<Object?> get props => <Object?>[books];
}

class DiscoveryError extends DiscoveryState {
  const DiscoveryError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
