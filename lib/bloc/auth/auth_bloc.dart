import 'package:bloc/bloc.dart';

import '../../models/user.dart';
import '../../services/auth_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({AuthService? authService})
      : _authService = authService ?? AuthService(),
        super(AuthStateLogout()) {
    on<AuthEventCheckSession>((event, emit) async {
      try {
        final hasToken = await _authService.hasToken();
        if (!hasToken) {
          emit(AuthStateLogout());
          return;
        }
        emit(AuthStateLoading());
        final user = await _authService.getMe();
        emit(AuthStateLogin(user));
      } on AuthException {
        await _authService.clearToken();
        emit(AuthStateLogout());
      } catch (_) {
        await _authService.clearToken();
        emit(AuthStateLogout());
      }
    });

    on<AuthEventLogin>((event, emit) async {
      try {
        emit(AuthStateLoading());
        final result = await _authService.login(
          email: event.email,
          password: event.pass,
        );
        emit(AuthStateLogin(result.user));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventRegister>((event, emit) async {
      try {
        emit(AuthStateLoading());
        final result = await _authService.register(
          name: event.name,
          email: event.email,
          password: event.pass,
        );
        emit(AuthStateLogin(result.user));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventLogout>((event, emit) async {
      try {
        emit(AuthStateLoading());
        await _authService.logout();
        emit(AuthStateLogout());
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventForgotPassword>((event, emit) async {
      try {
        emit(AuthStateLoading());
        final response = await _authService.forgotPassword(email: event.email);
        emit(AuthStateForgotPassword(response));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventResetPassword>((event, emit) async {
      try {
        emit(AuthStateLoading());
        await _authService.resetPassword(
          email: event.email,
          token: event.token,
          password: event.password,
          passwordConfirmation: event.passwordConfirmation,
        );
        emit(AuthStateResetPasswordSuccess());
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventGetMe>((event, emit) async {
      try {
        emit(AuthStateLoading());
        final user = await _authService.getMe();
        emit(AuthStateLogin(user));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventUpdateProfile>((event, emit) async {
      try {
        emit(AuthStateLoading());
        final user = await _authService.updateProfile(name: event.name);
        emit(AuthStateLogin(user));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });

    on<AuthEventChangePassword>((event, emit) async {
      try {
        emit(AuthStateLoading());
        await _authService.changePassword(
          currentPassword: event.currentPassword,
          password: event.password,
          passwordConfirmation: event.passwordConfirmation,
        );
        emit(AuthStatePasswordChanged());
        final user = await _authService.getMe();
        emit(AuthStateLogin(user));
      } on AuthException catch (e) {
        emit(AuthStateError(e.message));
      } catch (e) {
        emit(AuthStateError(e.toString()));
      }
    });
  }

  final AuthService _authService;
}
