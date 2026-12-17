part of 'auth_bloc.dart';

abstract class AuthEvent {}

class AuthEventCheckSession extends AuthEvent {}

class AuthEventLogin extends AuthEvent {
  AuthEventLogin(this.email, this.pass);

  final String email;
  final String pass;
}

class AuthEventRegister extends AuthEvent {
  AuthEventRegister(this.name, this.email, this.pass);

  final String name;
  final String email;
  final String pass;
}

class AuthEventLogout extends AuthEvent {}

class AuthEventForgotPassword extends AuthEvent {
  AuthEventForgotPassword(this.email);

  final String email;
}

class AuthEventResetPassword extends AuthEvent {
  AuthEventResetPassword({
    required this.email,
    required this.token,
    required this.password,
    required this.passwordConfirmation,
  });

  final String email;
  final String token;
  final String password;
  final String passwordConfirmation;
}

class AuthEventGetMe extends AuthEvent {}

class AuthEventUpdateProfile extends AuthEvent {
  AuthEventUpdateProfile(this.name);

  final String name;
}

class AuthEventChangePassword extends AuthEvent {
  AuthEventChangePassword({
    required this.currentPassword,
    required this.password,
    required this.passwordConfirmation,
  });

  final String currentPassword;
  final String password;
  final String passwordConfirmation;
}
