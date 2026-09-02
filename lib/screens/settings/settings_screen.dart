import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/screens/settings/account_settings.dart';
import 'package:expence_tracker/screens/settings/category_settings.dart';
import 'package:expence_tracker/screens/settings/label_settings.dart';
import 'package:expence_tracker/screens/settings/user_settings.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('Settings', style: textTheme.bodyLarge),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            const Gap(10),
            _SettingsSection(
              title: 'Accounts',
              textTheme: textTheme,
              icon: Icons.account_balance,
              description: 'Manage accounts',
              open: () {
                Navigator.push(context, MaterialPageRoute(builder: (context)=>AccountsSettings()));
              },
            ),
            _SettingsSection(
              title: 'Catogories',
              textTheme: textTheme,
              icon: Icons.category,
              description: 'Manage catogories',
              open: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>CategorySettings()));
              },
            ),
            _SettingsSection(
              title: 'User',
              textTheme: textTheme,
              icon: Icons.person,
              description: 'Manage user names, related to transaction',
              open: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context)=>UserSettings()));
              },
            ),
            _SettingsSection(
              title: 'labels',
              textTheme: textTheme,
              icon: Icons.label,
              description: 'Manage labels',
              open: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context)=>LabelSettings()));
              },
            ),
            Opacity(
              opacity: .5,
              child: _SettingsSection(
                title: 'Backup and restore',
                textTheme: textTheme,
                icon: Icons.backup,
                description: 'Save the progress and restore to another phone',
                open: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple data holder for one row inside a settings section.
class _SettingsItemData {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _SettingsItemData({
    required this.icon,
    required this.label,
    this.onTap,
    this.isDestructive = false,
  });
}

/// A titled group of settings rows. Handles the "only first/last item
/// rounded" rule automatically based on how many items are passed in.
class _SettingsSection extends StatelessWidget {
  final String title;
  final TextTheme textTheme;
  final String description;
  final VoidCallback open;
  final IconData icon;

  const _SettingsSection({
    required this.title,
    required this.textTheme,
    required this.description,
    required this.open,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    const double radius = 8;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: open,
      child: Container(
        width: double.maxFinite,
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(radius),
        ),
        padding: EdgeInsets.all(10),
        margin: EdgeInsets.only(bottom: 5),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Icon(icon, color: AppColors.secondary),
            Gap(15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium!.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(description, style: textTheme.labelSmall!.copyWith(color: AppColors.textSecondary,fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis,),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
