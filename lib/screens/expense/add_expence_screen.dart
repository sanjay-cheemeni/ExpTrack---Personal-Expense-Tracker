import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/accouont.dart';
import 'package:ExpTrack/model/category.dart';
import 'package:ExpTrack/model/enums/account_type.dart';
import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/model/expence_log.dart';
import 'package:ExpTrack/model/user.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/categories_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:ExpTrack/provider/labels_provider.dart';
import 'package:ExpTrack/provider/users_provider.dart';
import 'package:ExpTrack/screens/expense/widgets/account_picker_sheet.dart';
import 'package:ExpTrack/screens/expense/widgets/dropdown.dart';
import 'package:ExpTrack/screens/snackbar/snackabar.dart';
import 'package:ExpTrack/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class AddExpenceScreen extends ConsumerStatefulWidget {
  const AddExpenceScreen({super.key});

  @override
  ConsumerState<AddExpenceScreen> createState() => _AddExpenceScreenState();
}

class _AddExpenceScreenState extends ConsumerState<AddExpenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  Account? _selectedAccount;
  Category? _selectedCategory;
  TransactionType _selectedType = TransactionType.values.first;

  final Set<int> _selectedLabelIds = {};

  bool _isRelatedToPerson = false;
  User? _selectedUser;
  DateTime? _dueDate;

  bool _isSaving = false;
  bool _accountInitialized = false;

  static const int _maxLabels = 5;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _resetForm() {
  _formKey.currentState?.reset();
  _amountController.clear();
  _notesController.clear();

  setState(() {
    _selectedAccount = _accountInitialized ? _selectedAccount : null; // see note below
    _selectedCategory = null;
    _selectedType = TransactionType.values.first;
    _selectedLabelIds.clear();
    _isRelatedToPerson = false;
    _selectedUser = null;
    _dueDate = null;
  });
}

  Future<void> _pickAccount(List<Account> accounts) async {
    final picked = await showAccountPickerSheet(
      context,
      accounts: accounts,
      selected: _selectedAccount,
    );
    if (picked != null) setState(() => _selectedAccount = picked);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _toggleLabel(int id) {
    setState(() {
      if (_selectedLabelIds.contains(id)) {
        _selectedLabelIds.remove(id);
      } else {
        if (_selectedLabelIds.length >= _maxLabels) {
        

          AppSnackbar.show(context, message: 'You can pick up to $_maxLabels labels', type: AppSnackbarType.warning);

          return;
        }
        _selectedLabelIds.add(id);
      }
    });
  }

  Future<void> _handleSavePressed() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedAccount == null) {
     
      AppSnackbar.show(context, message: 'Please select an account', type: AppSnackbarType.warning);
      
      return;
    }
    if (_selectedCategory == null) {
      
       AppSnackbar.show(context, message: 'Please select a category', type: AppSnackbarType.warning);
      return;
    }
    if (_isRelatedToPerson && _selectedUser == null) {
      
       AppSnackbar.show(context, message: 'Please select a user', type: AppSnackbarType.warning);
      return;
    }

    setState(() => _isSaving = true);

    final log = ExpenseLog(
      accountId: _selectedAccount!.id!,
      categoryId: _selectedCategory!.id!,
      userId: _isRelatedToPerson ? _selectedUser!.id : null,
      labelIds: _selectedLabelIds.toList(),
      amount: double.parse(_amountController.text.trim()),
      transactionType: _selectedType,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      dueDate: _isRelatedToPerson ? _dueDate : null,
      isSettled: false,
      createdAt: DateTime.now(),
    );

    // final success = await DatabaseService.instance.addExpenceLog(log);
    final success = await ref.read(expenseLogsProvider.notifier).addExpenceLog(log);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      // Navigator.pop(context);
      AppSnackbar.show(context, message: 'Expense saved successfully', type: AppSnackbarType.success);

      
      _resetForm();
    } else {
      
      AppSnackbar.show(context, message: 'Failed to save expense', type: AppSnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final labelsAsync = ref.watch(labelsProvider);
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('New Expense', style: textTheme.bodyLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account — bottom sheet trigger with balance shown
              _FieldLabel('Account', textTheme: textTheme),
              const Gap(6),
              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => const Text('Failed to load accounts'),
                data: (accounts) {
                  if (accounts.isEmpty) {
                    return const Text('No accounts yet — add one first');
                  }
                  if (!_accountInitialized) {
                    _selectedAccount = accounts.first;
                    _accountInitialized = true;
                  }
                  return _AccountSelector(
                    account: _selectedAccount,
                    textTheme: textTheme,
                    onTap: () => _pickAccount(accounts),
                  );
                },
              ),
              const Gap(16),

              // Amount + Type — compact box
              _AmountTypeBox(
                amountController: _amountController,
                selectedType: _selectedType,
                onTypeChanged: (t) => setState(() => _selectedType = t),
              ),
              const Gap(16),

              // Category
              _FieldLabel('Category', textTheme: textTheme),
              const Gap(6),
              categoriesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => const Text('Failed to load categories'),
                data: (categories) {
                  if (categories.isEmpty) {
                    return const Text('No categories yet — add one first');
                  }
                  return AppDropdown<Category>(
                    value: _selectedCategory,
                    items: categories,
                    labelBuilder: (c) => c.name,
                    leadingBuilder: (c) => Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: c.color ?? AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  );
                },
              ),
              const Gap(16),

              // Labels
              _FieldLabel(
                'Labels (optional, up to $_maxLabels)',
                textTheme: textTheme,
              ),
              const Gap(6),
              labelsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => const Text('Failed to load labels'),
                data: (labels) {
                  if (labels.isEmpty) return const Text('No labels yet');
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: labels.map((label) {
                      final selected = _selectedLabelIds.contains(label.id);
                      return FilterChip(
                        label: Text(label.name),
                        selected: selected,
                        onSelected: (_) => _toggleLabel(label.id!),
                        showCheckmark: false,
                        selectedColor: AppColors.secondary.withOpacity(0.15),
                        backgroundColor: AppColors.primaryBackground,
                        labelStyle: textTheme.labelMedium?.copyWith(
                          color: selected
                              ? AppColors.secondary
                              : AppColors.textPrimary,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.secondary
                              : Colors.grey.shade200,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const Gap(20),

              // Related-to-person — expandable
              _ExpandablePersonSection(
                expanded: _isRelatedToPerson,
                onToggle: (v) => setState(() {
                  _isRelatedToPerson = v;
                  if (!v) {
                    _selectedUser = null;
                    _dueDate = null;
                  }
                }),
                textTheme: textTheme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Person', textTheme: textTheme),
                    const Gap(6),
                    usersAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => const Text('Failed to load people'),
                      data: (users) {
                        if (users.isEmpty) {
                          return const Text(
                            'No people added yet — add one first',
                          );
                        }
                        return AppDropdown<User>(
                          value: _selectedUser,
                          items: users,
                          labelBuilder: (u) => u.name,
                          icon: Icons.person_outline,
                          onChanged: (v) => setState(() => _selectedUser = v),
                        );
                      },
                    ),
                    const Gap(12),
                    _FieldLabel('Due Date', textTheme: textTheme),
                    const Gap(6),
                    InkWell(
                      onTap: _pickDueDate,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                            const Gap(10),
                            Text(
                              _dueDate == null
                                  ? 'Select a date'
                                  : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: _dueDate == null
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),

              // Notes
              _FieldLabel('Notes (optional)', textTheme: textTheme),
              const Gap(6),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: _inputDecoration(hint: 'Add any extra details'),
              ),
              const Gap(28),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _handleSavePressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      :  Text('Save',style: textTheme.bodyMedium?.copyWith(color: AppColors.textWhite,fontWeight: FontWeight.bold),),
                ),
              ),
              const Gap(20),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, String? prefixText}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      filled: true,
      fillColor: AppColors.primaryBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final TextTheme textTheme;

  const _FieldLabel(this.text, {required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
    );
  }
}

/// Tappable field that opens the account bottom sheet; shows the selected
/// account's name, type icon, and current balance inline.
class _AccountSelector extends StatelessWidget {
  final Account? account;
  final TextTheme textTheme;
  final VoidCallback onTap;

  const _AccountSelector({
    required this.account,
    required this.textTheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(
              account?.accountType == AccountType.inBank
                  ? Icons.account_balance
                  : Icons.wallet,
              size: 20,
              color: AppColors.secondary,
            ),
            const Gap(10),
            Expanded(
              child: Text(
                account?.name ?? 'Select an account',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (account != null)
              Text(
                '₹${account!.balance.toStringAsFixed(2)}',
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const Gap(6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact box combining the amount input with a debit/credit-style toggle.
class _AmountTypeBox extends StatelessWidget {
  final TextEditingController amountController;
  final TransactionType selectedType;
  final ValueChanged<TransactionType> onTypeChanged;

  const _AmountTypeBox({
    required this.amountController,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextFormField(
              
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(errorStyle: textTheme.bodyMedium?.copyWith(color:AppColors.debit),
               
                hintText: '0.00',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    Icons.currency_rupee,
                    size: 20,
                    color: const Color.fromARGB(255, 44, 60, 97),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return 'Required';
                final parsed = double.tryParse(trimmed);
                if (parsed == null) return 'Invalid';
                if (parsed <= 0) return '> 0';
                return null;
              },
            ),
          ),
          const Gap(10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: TransactionType.values.map((type) {
              final isSelected = type == selectedType;
              final isDebit =
                  type.name.toLowerCase().contains('debit') ||
                  type.name.toLowerCase().contains('expense');
              final color = isDebit
                  ? Colors.red
                  : Colors.green;

              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: InkWell(
                  onTap: () => onTypeChanged(type),
                  child: Container(
                    // width: 50,
                    height: 40,
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: isSelected
                          ? color.withOpacity(0.25)
                          : Colors.white,
                          
                      // shape: BoxShape.circle,
                      
                    ),
                    child: Center(child: Text(isDebit?'Debit':'Credit',style: TextStyle(color:isSelected? color:AppColors.textSecondary),))
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Header row + animated expanding body, replacing the old switch.
/// Tapping the header toggles `expanded`; the body cross-fades/grows in.
class _ExpandablePersonSection extends StatelessWidget {
  final bool expanded;
  final ValueChanged<bool> onToggle;
  final TextTheme textTheme;
  final Widget child;

  const _ExpandablePersonSection({
    required this.expanded,
    required this.onToggle,
    required this.textTheme,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: expanded
              ? AppColors.secondary.withOpacity(0.4)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => onToggle(!expanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 20,
                    color: AppColors.secondary,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Related to a person',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'e.g. money you owe or are owed',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: child,
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}
