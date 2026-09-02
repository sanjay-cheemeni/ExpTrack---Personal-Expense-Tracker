import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final Widget Function(T)? leadingBuilder; // NEW — e.g. category color dot
  final String? hint;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    this.icon,
    this.leadingBuilder,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    Widget itemRow(T item, {bool bold = false}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingBuilder != null) ...[
              leadingBuilder!(item),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                labelBuilder(item),
                style: theme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(canvasColor: Colors.white),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<T>(
            value: value,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            iconSize: 22,
            iconEnabledColor: AppColors.textSecondary,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(12),
            elevation: 3,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              prefixIcon: icon != null
                  ? Icon(icon, size: 20, color: AppColors.textSecondary)
                  : null,
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              hintText: hint,
              hintStyle: theme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: itemRow(item)))
                .toList(),
            selectedItemBuilder: (context) =>
                items.map((item) => Align(alignment: Alignment.centerLeft, child: itemRow(item, bold: true))).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}