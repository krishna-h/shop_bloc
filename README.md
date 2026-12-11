# ShopBloc — Flutter e-commerce app (BLoC)

Demo login: `demo@shop.com` / `password` (pre-filled). Sign up also works (kept in memory).

Architecture: **MVVM** with `flutter_bloc` — each ViewModel is a Bloc/Cubit.

```
lib/
  main.dart
  app.dart                     dependency wiring (repositories → ViewModels) + auth-driven root
  core/theme/                  AppTheme
  data/                        MODEL layer
    models/                    Product, CartItem, User
    repositories/              AuthRepository, ProductRepository (interfaces)
                               MockAuthRepository, MockProductRepository (in-memory)
  features/
    <feature>/
      view/                    VIEW: widgets only — render state, dispatch events
      view/widgets/            feature-specific reusable widgets
      view_model/              VIEWMODEL: <feature>_view_model.dart + _event.dart + _state.dart
```

| Feature    | View(s)                       | ViewModel             |
|------------|-------------------------------|-----------------------|
| auth       | LoginView, SignupView         | AuthViewModel         |
| shell      | MainShellView (bottom nav)    | NavigationViewModel   |
| dashboard  | DashboardView                 | ProductViewModel      |
| product    | ProductDetailsView            | ProductViewModel      |
| search     | SearchView                    | SearchViewModel       |
| cart       | CartView                      | CartViewModel         |
| checkout   | CheckoutView                  | CheckoutViewModel     |
| menu       | MenuView                      | Auth/Product/Cart VMs |

Rules: Views never call repositories; ViewModels never import widgets;
repositories are injected by interface, so swapping mock → real API is a one-line change in `app.dart`.

Run: `flutter run` · Test: `flutter test`

## OTP & PIN input

Reusable widgets in `lib/core/widgets/`:

| Widget | Used in | How it works |
|---|---|---|
| `OtpInput` | Sign up → `OtpVerifyView` | Visible boxes on top of ONE hidden `TextField` with `AutofillHints.oneTimeCode` → SMS autofill (iOS "From Messages", Android autofill), paste fills all boxes, digits only, auto-submits at the last digit. |
| `PinPad` | Checkout → `PinConfirmSheet` (card/UPI only) | Dots + custom keypad (no system keyboard), haptics, hardware keyboard support. |
| `Shake` | both | Bump an `errorCount` int to shake + clear on a wrong code/PIN. |

ViewModels: `OtpViewModel` (send code, 30 s resend countdown, verify) and
`PinViewModel` (verify, 3 attempts then lock). Demo OTP and PIN are both `1234`
(`MockAuthRepository.demoOtp` / `demoPin`).
