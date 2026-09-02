import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/services/database_service/helper.dart';
import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter/material.dart';
import 'package:expence_tracker/model/enums/account_type.dart';
import 'package:expence_tracker/model/expence_log.dart';
import 'package:expence_tracker/model/enums/transaction_type.dart';

class DbTestScreen extends StatefulWidget {
  const DbTestScreen({super.key});

  @override
  State<DbTestScreen> createState() => _DbTestScreenState();
}

class _DbTestScreenState extends State<DbTestScreen> {
  final _accNameCtrl = TextEditingController(text: 'Test Wallet');
  final _accBalanceCtrl = TextEditingController(text: '1000');
  AccountType _accType = AccountType.inHand;

  final _amountCtrl = TextEditingController(text: '50');
  final _categoryCtrl = TextEditingController(text: 'Food');
  int? _selectedAccountId;
  TransactionType _txnType = TransactionType.debit;

  String _log = '';

  void _append(String msg) => setState(() => _log = '$msg\n$_log');

  Future<void> _addAccount() async {
    final account = Account(
      name: _accNameCtrl.text,
      accountType: _accType,
      balance: double.tryParse(_accBalanceCtrl.text) ?? 0,
      createdAt: DateTime.now(),
      lastBalance: double.tryParse(_accBalanceCtrl.text) ?? 0,
    );

    final db = await DatabaseService.instance.database;
    try {
      final id = await db.insert(expenceAccountTable, account.toMap()..remove('id'));
      _selectedAccountId = id;
      _append('Account added: id=$id, name=${account.name}');
    } catch (e) {
      _append('Account insert failed: $e');
    }
  }

  Future<void> _addExpenseLog() async {
    if (_selectedAccountId == null) {
      _append('Add an account first (need accountId).');
      return;
    }

    final log = ExpenseLog(
      accountId: _selectedAccountId!,
      amount: double.tryParse(_amountCtrl.text) ?? 0,
      transactionType: _txnType,
      category: _categoryCtrl.text,
      createdAt: DateTime.now(),
    );

    final result = await DatabaseService.instance.addExpenceLog(log);
    if (result) {
      _append('ExpenseLog added');
    } else {
      _append('ExpenseLog insert failed.');
    }
  }

  Future<void> _dumpTables() async {
    final db = await DatabaseService.instance.database;
    final accounts = await db.query(expenceAccountTable);
    final logs = await db.query(expenceLogTable);
    _append('--- accounts (${accounts.length}) ---');
    for (final row in accounts) _append(row.toString());
    _append('--- expense_logs (${logs.length}) ---');
    for (final row in logs) _append(row.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Test')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Account', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(controller: _accNameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: _accBalanceCtrl, decoration: const InputDecoration(labelText: 'Balance'), keyboardType: TextInputType.number),
              DropdownButton<AccountType>(
                value: _accType,
                items: AccountType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                    .toList(),
                onChanged: (v) => setState(() => _accType = v!),
              ),
              ElevatedButton(onPressed: _addAccount, child: const Text('Add Account')),

              const SizedBox(height: 20),
              const Text('Add Expense Log', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Using accountId: ${_selectedAccountId ?? "none yet"}'),
              TextField(controller: _amountCtrl, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
              TextField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
              DropdownButton<TransactionType>(
                value: _txnType,
                items: TransactionType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                    .toList(),
                onChanged: (v) => setState(() => _txnType = v!),
              ),
              ElevatedButton(onPressed: _addExpenseLog, child: const Text('Add Expense Log')),

              const SizedBox(height: 20),
              ElevatedButton(onPressed: _dumpTables, child: const Text('Dump Tables to Log')),

              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black87,
                child: Text(_log, style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}