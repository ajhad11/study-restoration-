import '../../../data/models/profile_model.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final ProfileModel user;
  const Authenticated(this.user);

  bool get isAdmin => user.isAdmin;
  bool get isSupervisor => user.isSupervisor;
}

class Unauthenticated extends AuthState {
  final String? errorMessage;
  const Unauthenticated({this.errorMessage});
}
