import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/category.dart';
import 'package:ExpTrack/screens/settings/widgets/add_category_modal.dart';
import 'package:ExpTrack/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class CategorySettings extends StatefulWidget {
  const CategorySettings({super.key});

  @override
  State<CategorySettings> createState() => _CategorySettingsState();
}

class _CategorySettingsState extends State<CategorySettings> {
  late Future<List<Category>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() {
    _categoriesFuture = DatabaseService.instance.getAllCategories();
  }

  Future<void> _refresh() async {
    setState(_loadCategories);
    await _categoriesFuture;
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
        title: Text('Manage Categories', style: textTheme.bodyLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showAddCategorySheet(context);
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Category>>(
          future: _categoriesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final categories = snapshot.data ?? [];

            if (categories.isEmpty) {
              return const Center(child: Text('No categories yet'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryTile(
                  title: category.name,
                  color: category.color,
                  textTheme: textTheme,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final String title;
  final Color? color;
  final TextTheme textTheme;

  const CategoryTile({
    super.key,
    required this.title,
    required this.color,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    const double radius = 8;
    final textTheme = Theme.of(context).textTheme;
    final swatch = color ?? AppColors.secondary;

    return Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(radius),
      ),
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 5),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
          ),
          const Gap(15),
          Text(
            title,
            style: textTheme.bodyMedium!.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
