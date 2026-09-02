import 'package:flutter/material.dart';

class AddExpenceScreen extends StatelessWidget {
  const AddExpenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('New Expense', style: textTheme.bodyLarge),
      ),
      body: Center(
        child: Text('Add expense'),
      ),
    );
  }
}