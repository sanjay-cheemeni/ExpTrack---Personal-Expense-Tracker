import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/enums/account_type.dart';
import 'package:expence_tracker/screens/dashboard/widgets/account_tile.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

class DashBoardPage extends StatelessWidget {
  const DashBoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            const Gap(55),

            // Header
            Row(
              children: [
                Icon(Icons.balance,color: const Color.fromARGB(255, 14, 55, 189),),
                Gap(10),
                Text('ExpTrack', style: textTheme.bodyLarge),
              ],
            ),
            const Gap(4),
            Text(
              'personal expense tracker.',
              style: textTheme.labelMedium,
            ),

            const Gap(20),

            // Accounts
            Text('Accounts', style: textTheme.bodyMedium),
            const Gap(8),

            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 2,
                itemBuilder: (context, index) {
                  return AccountItem(
                    name: 'State bank of India',
                    balance:17.50,
                    last_balance: 100,
                    type: AccountType.inBank,
                  );
                },
              ),
            ),

            const Gap(20),

            // Analytics
            Text('Analytics', style: textTheme.bodyMedium),
            const Gap(8),

            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.primaryBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Analytics')),
            ),

            const Gap(20),

            // Recent Transactions
            Text('Recent Transactions', style: textTheme.bodyMedium),
            const Gap(8),

            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.primaryBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Recent Transactions')),
            ),

            const Gap(20),
          ],
        ),
      ),
    );
  }
}
