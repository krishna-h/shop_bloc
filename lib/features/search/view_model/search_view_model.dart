import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/repositories/product_repository.dart';
import 'package:shop_bloc/data/models/product.dart';

part 'search_event.dart';
part 'search_state.dart';

/// ViewModel for the search feature: holds UI state, talks to repositories.
class SearchViewModel extends Bloc<SearchQueryChanged, SearchState> {
  final ProductRepository repository;

  SearchViewModel(this.repository) : super(const SearchIdle()) {
    // restartable(): a new keystroke cancels the in-flight search.
    on<SearchQueryChanged>((event, emit) async {
      if (event.query.trim().isEmpty) {
        emit(const SearchIdle());
        return;
      }
      emit(const SearchLoading());
      final results = await repository.search(event.query);
      emit(SearchResults(event.query, results));
    }, transformer: restartable());
  }
}
