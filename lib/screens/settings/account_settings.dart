import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/accouont.dart';
import 'package:ExpTrack/model/enums/account_type.dart';
import 'package:ExpTrack/screens/settings/widgets/add_account_modal.dart';
import 'package:ExpTrack/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class AccountsSettings extends StatefulWidget {
  const AccountsSettings({super.key});

  @override
  State<AccountsSettings> createState() => _AccountsSettingsState();
}

class _AccountsSettingsState extends State<AccountsSettings> {
  late Future<List<Account>> _accountsFuture;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  void _loadAccounts() {
    _accountsFuture = DatabaseService.instance.getAllAccounts();
  }

  Future<void> _refresh() async {
    setState(_loadAccounts);
    await _accountsFuture;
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
        title: Text('Manage Accounts', style: textTheme.bodyLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showAddAccountSheet(context);
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Account>>(
          future: _accountsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final accounts = snapshot.data ?? [];

            if (accounts.isEmpty) {
              return const Center(child: Text('No accounts yet'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final account = accounts[index];
                return AccountTile(
                  title: account.name,
                  description: account.accountType == AccountType.inBank
                      ? 'Bank Account'
                      : 'Wallet',
                  textTheme: textTheme,
                  type: account.accountType,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class AccountTile extends StatelessWidget {
  final String title;
  final TextTheme textTheme;
  final String description;
  final AccountType type;

  const AccountTile({
    super.key,
    required this.title,
    required this.textTheme,
    required this.description,
    required this.type,
  });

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
          Icon(
            type == AccountType.inBank ? Icons.account_balance : Icons.wallet,
            color: AppColors.secondary,
          ),
          const Gap(15),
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
              Text(
                description,
                style: textTheme.labelSmall!.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
