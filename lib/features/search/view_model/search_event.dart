part of 'search_view_model.dart';

class SearchQueryChanged extends Equatable {
  final String query;
  const SearchQueryChanged(this.query);
  @override
  List<Object?> get props => [query];
}
