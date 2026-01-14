import 'package:flutter/material.dart';

// خيارات الترتيب المتاحة
enum SortOption { name, date, size }

// ويدجت قائمة خيارات الترتيب - تظهر من الأسفل لتسمح للمستخدم باختيار طريقة ترتيب الملفات
class SortOptionSheet extends StatelessWidget {
  final SortOption currentSort; // خيار الترتيب الحالي
  final bool isAscending; // هل الترتيب تصاعدي؟
  final Function(SortOption, bool) onSortChanged; // دالة تُنفذ عند تغيير خيارات الترتيب

  const SortOptionSheet({
    super.key,
    required this.currentSort,
    required this.isAscending,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sort by',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          // خيارات الترتيب (الاسم، التاريخ، الحجم)
          _buildOption(context, 'Name', SortOption.name),
          _buildOption(context, 'Date Modified', SortOption.date),
          _buildOption(context, 'Size', SortOption.size),
          const Divider(),
          // خيار الترتيب التصاعدي/التنازلي
          SwitchListTile(
            title: const Text('Ascending Order'),
            value: isAscending,
            onChanged: (value) => onSortChanged(currentSort, value),
          ),
        ],
      ),
    );
  }

  // بناء خيار واحد في القائمة
  Widget _buildOption(BuildContext context, String title, SortOption option) {
    final isSelected = currentSort == option;
    return ListTile(
      title: Text(title),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: () {
        onSortChanged(option, isAscending);
        Navigator.pop(context);
      },
    );
  }
}
