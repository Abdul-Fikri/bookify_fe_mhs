part of 'auth_bloc.dart';

abstract class AuthState {}

class AuthStateLogin extends AuthState {
  AuthStateLogin(this.user);

  final User user;
}

class AuthStateLoading extends AuthState {}

class AuthStateLogout extends AuthState {}

class AuthStateError extends AuthState {
  AuthStateError(this.message);

  final String message;
}

class AuthStateForgotPassword extends AuthState {
  AuthStateForgotPassword(this.response);

  final ForgotPasswordResponse response;
}

class AuthStateResetPasswordSuccess extends AuthState {}

class AuthStatePasswordChanged extends AuthState {}
