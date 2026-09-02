import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expence_tracker/model/label.dart';

class LabelsNotifier extends AsyncNotifier<List<Label>> {
  @override
  Future<List<Label>> build() async {
    return DatabaseService.instance.getAllLabels();
  }

  Future<void> _refresh() async {
    state = await AsyncValue.guard(
      () => DatabaseService.instance.getAllLabels(),
    );
  }

  /// Returns true on success.
  Future<bool> addLabel(Label label) async {
    final success = await DatabaseService.instance.addLabel(label);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> updateLabel(Label label) async {
    final success = await DatabaseService.instance.updateLabel(label);
    if (success) await _refresh();
    return success;
  }

  /// Returns true on success.
  Future<bool> deleteLabel(int id) async {
    final success = await DatabaseService.instance.deleteLabel(id);
    if (success) await _refresh();
    return success;
  }
}

final labelsProvider = AsyncNotifierProvider<LabelsNotifier, List<Label>>(
  LabelsNotifier.new,
);