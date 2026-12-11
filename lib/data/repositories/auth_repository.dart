import 'package:shop_bloc/data/models/user.dart';

/// Contract the auth ViewModel depends on. Swap the implementation
/// (mock → REST/Firebase) in app.dart without touching any feature code.
abstract interface class AuthRepository {
  Future<User> login(String email, String password);
  Future<User> signup(String name, String email, String password);
  Future<void> logout();

  /// Sends a one-time code to [email]. Throws if the email is already taken.
  Future<void> sendOtp(String email);

  /// Returns true when [code] matches the code sent to [email].
  Future<bool> verifyOtp(String email, String code);

  /// Returns true when [pin] is the user's transaction PIN.
  Future<bool> verifyPin(String pin);
}
