import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expence_tracker/model/category.dart';

class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    return DatabaseService.instance.getAllCategories();
  }

  Future<void> _refresh() async {
    state = await AsyncValue.guard(
      () => DatabaseService.instance.getAllCategories(),
    );
  }

  /// Returns true on success.
  Future<bool> addCategory(Category category) async {
    final success = await DatabaseService.instance.addCategory(category);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> updateCategory(Category category) async {
    final success = await DatabaseService.instance.updateCategory(category);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> deleteCategory(int id) async {
    final success = await DatabaseService.instance.deleteCategory(id);
    if (success) await _refresh();
    return success;
  }
}

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
  CategoriesNotifier.new,
);