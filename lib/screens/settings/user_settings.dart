import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/user.dart';
import 'package:expence_tracker/screens/settings/widgets/add_user_modal.dart';
import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class UserSettings extends StatefulWidget {
  const UserSettings({super.key});

  @override
  State<UserSettings> createState() => _UserSettingsState();
}

class _UserSettingsState extends State<UserSettings> {
  late Future<List<User>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    _usersFuture = DatabaseService.instance.getAllUsers();
  }

  Future<void> _refresh() async {
    setState(_loadUsers);
    await _usersFuture;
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
        title: Text('Manage People', style: textTheme.bodyLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddUserSheet(context),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<User>>(
          future: _usersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final users = snapshot.data ?? [];

            if (users.isEmpty) {
              return const Center(child: Text('No people added yet'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return UserTile(title: user.name, textTheme: textTheme);
              },
            );
          },
        ),
      ),
    );
  }
}

class UserTile extends StatelessWidget {
  final String title;
  final TextTheme textTheme;

  const UserTile({super.key, required this.title, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    const double radius = 8;
    final textTheme = Theme.of(context).textTheme;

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
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.secondary.withOpacity(0.15),
            child: Text(
              title.isNotEmpty ? title[0].toUpperCase() : '?',
              style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700),
            ),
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