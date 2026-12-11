import 'package:flutter_test/flutter_test.dart';
import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/search/view_model/search_view_model.dart';
import 'package:shop_bloc/data/repositories/mock_auth_repository.dart';
import 'package:shop_bloc/data/repositories/mock_product_repository.dart';

void main() {
  group('CartViewModel', () {
    test('add, increment, change quantity, remove', () async {
      final products = await MockProductRepository().fetchProducts();
      final bloc = CartViewModel();
      final p = products.first;

      bloc.add(CartItemAdded(p));
      bloc.add(CartItemAdded(p, quantity: 2));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.itemCount, 3);
      expect(bloc.state.subtotal, closeTo(p.price * 3, 0.001));

      bloc.add(CartQuantityChanged(p, 0));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.items, isEmpty);
      expect(bloc.state.total, 0);
      await bloc.close();
    });
  });

  group('AuthViewModel', () {
    test('login success and failure', () async {
      final bloc = AuthViewModel(MockAuthRepository());
      bloc.add(const LoginRequested('demo@shop.com', 'wrong!'));
      await expectLater(
        bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      bloc.add(const LoginRequested('demo@shop.com', 'password'));
      await expectLater(
        bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<Authenticated>()]),
      );
      await bloc.close();
    });

    test('signup then duplicate signup fails', () async {
      final bloc = AuthViewModel(MockAuthRepository());
      bloc.add(const SignupRequested('Ann', 'ann@x.com', 'secret1'));
      await expectLater(
        bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<Authenticated>()]),
      );
      bloc.add(const SignupRequested('Ann', 'ann@x.com', 'secret1'));
      await expectLater(
        bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );
      await bloc.close();
    });
  });

  test('SearchViewModel finds products', () async {
    final bloc = SearchViewModel(MockProductRepository());
    bloc.add(const SearchQueryChanged('watch'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<SearchLoading>(),
        isA<SearchResults>().having((s) => s.products.length, 'count', 1),
      ]),
    );
    await bloc.close();
  });
}
