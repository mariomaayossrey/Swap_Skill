import 'package:bloc/bloc.dart';
import 'package:swapskill/core/services/firebase_auth_service.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;

  AuthCubit({
    required FirebaseAuthService authService,
    required FirebaseUserService userService,
  })  : _authService = authService,
        _userService = userService,
        super(AuthInitial()) {
    _authService.authStateChanges.listen((user) {
      if (user != null) {
        _loadUser(user.uid);
      } else {
        emit(AuthUnauthenticated());
      }
    });
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading());
      final user = await _authService.signUpWithEmailAndPassword(email, password);
      if (user != null) {
        final userModel = UserModel(
          id: user.uid,
          email: email,
          name: name,
          createdAt: DateTime.now(),
        );
        await _userService.createUser(userModel);
        emit(AuthAuthenticated(userModel));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      emit(AuthLoading());
      final user = await _authService.signInWithEmailAndPassword(email, password);
      if (user != null) {
        await _loadUser(user.uid);
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    emit(AuthUnauthenticated());
  }

  Future<void> _loadUser(String userId) async {
    try {
      final user = await _userService.getUser(userId);
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}