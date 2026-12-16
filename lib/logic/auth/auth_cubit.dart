import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';

/// Вся логіка авторизації: сесія, вхід, реєстрація, вихід.
/// UI лише викликає методи і реагує на [AuthState].
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, this._network) : super(const AuthInitial());

  static const String offlineMessage =
      'Немає інтернету. Перевірте зʼєднання і спробуйте ще раз';

  final IAuthRepository _auth;
  final IConnectivityService _network;

  /// Автологін: перевірка збереженої сесії при старті.
  Future<void> checkSession() async {
    final user = await _auth.currentUser();
    _emit(user == null ? const Unauthenticated() : Authenticated(user));
  }

  Future<void> login({required String email, required String password}) {
    return _authenticate(() => _auth.login(email: email, password: password));
  }

  Future<void> register({
    required String name,
    required String email,
    required String room,
    required String password,
  }) {
    return _authenticate(
      () => _auth.register(
        name: name,
        email: email,
        room: room,
        password: password,
      ),
    );
  }

  Future<void> logout() async {
    _emit(const AuthLoading());
    await _auth.logout();
    _emit(const Unauthenticated());
  }

  Future<void> _authenticate(Future<User> Function() action) async {
    _emit(const AuthLoading());
    if (!await _network.isOnline()) {
      _emit(const Unauthenticated(error: offlineMessage));
      return;
    }
    try {
      _emit(Authenticated(await action()));
    } on AuthException catch (error) {
      _emit(Unauthenticated(error: error.message));
    }
  }

  void _emit(AuthState state) {
    if (!isClosed) emit(state);
  }
}
