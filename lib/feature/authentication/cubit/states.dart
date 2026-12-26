import '../models/user_model.dart';

/// Who is using the app. Without a [user] everything stays on this phone.
class UserState {
  const UserState({this.user, this.busy = false});

  final UserModel? user;

  /// True while a request about the account is on its way.
  final bool busy;

  /// True until the favorites and the bag of the account are known.
  bool get isLoading => user != null && !user!.isLoaded;

  UserState withBusy(bool busy) => UserState(user: user, busy: busy);
}
