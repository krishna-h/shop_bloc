import 'package:flutter_test/flutter_test.dart';
import 'package:shop_bloc/core/widgets/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_bloc/app.dart';

void main() {
  testWidgets('login → add to cart → cart → checkout', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ShopApp());
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('Shop smarter, every day'), findsOneWidget); // splash
    await tester.pump(const Duration(seconds: 1)); // splash ends
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(GlassButton, 'Login'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Popular products'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
    await tester.pump(const Duration(seconds: 2));
    // SnackBar's dismiss timer only starts on the frame after it has fully
    // appeared, so settle, then let the 1 s timer run and the exit animate.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('My Cart (1)'), findsOneWidget);
    expect(find.textContaining('added to cart'), findsNothing);

    await tester.tap(find.text('Proceed to checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Shipping address'), findsOneWidget);
  });
}
