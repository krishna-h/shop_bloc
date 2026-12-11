part of 'search_view_model.dart';

sealed class SearchState extends Equatable {
  const SearchState();
  @override
  List<Object?> get props => [];
}

class SearchIdle extends SearchState {
  const SearchIdle();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchResults extends SearchState {
  final String query;
  final List<Product> products;
  const SearchResults(this.query, this.products);
  @override
  List<Object?> get props => [query, products];
}
