import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

sealed class UsersState {
  const UsersState();
}

final class UsersLoading extends UsersState {
  const UsersLoading();
}

final class UsersError extends UsersState {
  const UsersError(this.error);
  final ApiException error;
}

final class UsersEmpty extends UsersState {
  const UsersEmpty();
}

final class UsersData extends UsersState {
  const UsersData(this.users);
  final List<User> users;
}

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  UsersState _state = const UsersLoading();
  UsersState get state => _state;

  bool _disposed = false;

  Future<void> load() async {
    _set(const UsersLoading());
    try {
      final users = await _repo.fetchUsers();
      _set(users.isEmpty ? const UsersEmpty() : UsersData(users));
    } on ApiException catch (e) {
      _set(UsersError(e));
    }
  }

  // The model outlives nothing: if the screen is gone when the future
  // completes, drop the result instead of notifying a disposed notifier.
  void _set(UsersState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
