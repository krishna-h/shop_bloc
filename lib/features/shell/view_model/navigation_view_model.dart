import 'package:flutter_bloc/flutter_bloc.dart';

/// Selected bottom-navigation tab: 0 Home, 1 Search, 2 Cart, 3 Menu.
class NavigationViewModel extends Cubit<int> {
  NavigationViewModel() : super(0);

  void select(int index) => emit(index);
}
