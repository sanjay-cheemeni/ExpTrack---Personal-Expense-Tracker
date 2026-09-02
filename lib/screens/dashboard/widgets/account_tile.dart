import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/enums/account_type.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

class AccountItem extends StatelessWidget {
  const AccountItem({
    super.key,
    required this.balance,
    required this.last_balance,
    required this.type,
    this.name,
  });

  final balance;
  final last_balance;
  final AccountType type;
  final name;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: screenWidth * 0.6,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        // gradient: LinearGradient(
        //   colors: [const Color.fromARGB(255, 4, 23, 65), AppColors.primary],
        //   begin: Alignment.topLeft,
        //   end: Alignment.bottomRight,
        // ),
        color: const Color.fromARGB(255, 14, 55, 189),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Account name
          Row(
            children: [
              type == AccountType.inHand
                  ? Icon(Icons.money, size: 14, color: Colors.white)
                  : Icon(Icons.account_balance, size: 14, color: Colors.white),
              const Gap(5),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall!.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),

          // Balance
          Expanded(
            child: Center(
              child: Text(
                '₹ ${balance.toStringAsFixed(2)}',
                style: textTheme.bodyLarge?.copyWith(
                  fontFamily: GoogleFonts.spaceMono().fontFamily,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const Gap(2),

          // Recent change
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${type == AccountType.inBank ? 'Bank' : 'Wallet'}   ',
                style: textTheme.labelSmall!.copyWith(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
              Spacer(),
              Text(
                '₹${(balance - last_balance).toStringAsFixed(2)}',
                style: textTheme.labelSmall!.copyWith(
                  fontSize: 12,
                  color: balance > last_balance
                      ? Color.fromARGB(255, 116, 236, 120)
                      : last_balance == balance
                      ? Colors.grey
                      : const Color.fromARGB(255, 255, 107, 96),
                ),
              ),
              Gap(5),

              last_balance < balance
                  ? const Icon(
                      Icons.trending_up,
                      size: 15,
                      color: Color.fromARGB(255, 116, 236, 120),
                    )
                  : last_balance == balance
                  ? const Icon(Icons.remove, size: 15, color: Colors.grey)
                  : const Icon(
                      Icons.trending_down,
                      size: 15,
                      color: const Color.fromARGB(255, 255, 107, 96),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
