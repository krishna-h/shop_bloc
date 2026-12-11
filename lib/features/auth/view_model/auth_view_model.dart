import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/repositories/auth_repository.dart';
import 'package:shop_bloc/data/models/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// ViewModel for the auth feature: holds UI state, talks to repositories.
class AuthViewModel extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthViewModel(this.repository) : super(const AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(const AuthLoading());
      try {
        emit(
          Authenticated(await repository.login(event.email, event.password)),
        );
      } catch (e) {
        emit(AuthFailure(_message(e)));
      }
    });

    on<SignupRequested>((event, emit) async {
      emit(const AuthLoading());
      try {
        emit(
          Authenticated(
            await repository.signup(event.name, event.email, event.password),
          ),
        );
      } catch (e) {
        emit(AuthFailure(_message(e)));
      }
    });

    on<LogoutRequested>((event, emit) async {
      await repository.logout();
      emit(const AuthInitial());
    });
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
