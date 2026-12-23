import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_app/core/errors/error_messages.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/feature/authentication/cubit/states.dart';
import '../models/user_model.dart';

class UserCubit extends Cubit<UserState> {
  final FirebaseDataBase _firebaseDataBase;

  UserCubit(this._firebaseDataBase) : super(UserInitial());

  Future<void> signUp(String name, String email, String password) async {
    emit(UserLoading());
    try {
      final user = await _firebaseDataBase.signUp(
        name: name,
        email: email,
        password: password,
      );
      emit(UserSuccess(user));
    } catch (e) {
      emit(UserError(friendlyErrorMessage(e)));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(UserLoading());
    try {
      final user = await _firebaseDataBase.signIn(email, password);
      emit(UserSuccess(user));
    } catch (e) {
      emit(UserError(friendlyErrorMessage(e)));
    }
  }

  /// Restores the signed-in account on launch. Returns false when nobody is
  /// signed in or the profile cannot be read.
  Future<bool> restoreSession() async {
    try {
      final user = await _firebaseDataBase.getCurrentUser();
      if (user == null) return false;
      emit(UserSuccess(user));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Sends a reset email. Returns null on success or a message to show.
  Future<String?> sendPasswordReset(String email) async {
    try {
      await _firebaseDataBase.sendPasswordReset(email);
      return null;
    } catch (e) {
      return friendlyErrorMessage(e);
    }
  }

  Future<void> updateFavList(UserModel user, List<String> favList) async {
    emit(UserLoading());
    try {
      await _firebaseDataBase.updateFavList(user.id, favList);
      final updatedUser = user.copyWith(favList: favList);
      emit(UserSuccess(updatedUser));
    } catch (e) {
      emit(UserError(friendlyErrorMessage(e)));
    }
  }

  Future<void> signOut() async {
    emit(UserLoading());
    try {
      await _firebaseDataBase.signOut();
      emit(UserLoggedOut());
    } catch (e) {
      emit(UserError(friendlyErrorMessage(e)));
    }
  }
}
