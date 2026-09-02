import 'package:expence_tracker/model/user.dart';
import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UsersNotifier extends AsyncNotifier<List<User>> {
  @override
  Future<List<User>> build() async {
    return DatabaseService.instance.getAllUsers();
  }

  Future<void> _refresh() async {
    state = await AsyncValue.guard(
      () => DatabaseService.instance.getAllUsers(),
    );
  }

  /// Returns true on success.
  Future<bool> addUser(User user) async {
    final success = await DatabaseService.instance.addUser(user);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> updateUser(User user) async {
    final success = await DatabaseService.instance.updateUser(user);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> deleteUser(int id) async {
    final success = await DatabaseService.instance.deleteUser(id);
    if (success) await _refresh();
    return success;
  }
}

final usersProvider = AsyncNotifierProvider<UsersNotifier, List<User>>(
  UsersNotifier.new,
);