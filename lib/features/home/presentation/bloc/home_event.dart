import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class FeedIsLoading extends HomeEvent {
  const FeedIsLoading();
}

class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

class HomeNextPageRequested extends HomeEvent {
  const HomeNextPageRequested();
}

class HomeCategoryChanged extends HomeEvent {
  const HomeCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}
