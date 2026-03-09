part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested(this.email, this.password);

  @override
  List<Object> get props => [email, password];
}

class RegisterRequested extends AuthEvent {
  final String nom;
  final String email;
  final String password;
  final String tel;

  const RegisterRequested(this.nom, this.email, this.password, this.tel);

  @override
  List<Object> get props => [nom, email, password, tel];
}

class LogoutRequested extends AuthEvent {}
