import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/label.dart';
import 'package:ExpTrack/screens/settings/widgets/add_label_modal.dart';
import 'package:ExpTrack/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class LabelSettings extends StatefulWidget {
  const LabelSettings({super.key});

  @override
  State<LabelSettings> createState() => _LabelSettingsState();
}

class _LabelSettingsState extends State<LabelSettings> {
  late Future<List<Label>> _labelsFuture;

  @override
  void initState() {
    super.initState();
    _loadLabels();
  }

  void _loadLabels() {
    _labelsFuture = DatabaseService.instance.getAllLabels();
  }

  Future<void> _refresh() async {
    setState(_loadLabels);
    await _labelsFuture;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('Manage Labels', style: textTheme.bodyLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showAddLabelSheet(context);
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Label>>(
          future: _labelsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final labels = snapshot.data ?? [];

            if (labels.isEmpty) {
              return const Center(child: Text('No labels yet'));
            }

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: labels
                    .map((label) => LabelChip(title: label.name))
                    .toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LabelChip extends StatelessWidget {
  final String title;

  const LabelChip({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: textTheme.bodyMedium!.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
