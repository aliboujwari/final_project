import 'package:flutter/material.dart';

// ويدجت شريط البحث - يسمح للمستخدم بالبحث عن الملفات والمجلدات بالاسم
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller; // المتحكم في نص البحث
  final VoidCallback? onClear; // دالة تُنفذ عند مسح نص البحث
  final ValueChanged<String>? onChanged; // دالة تُنفذ عند تغيير نص البحث

  const SearchBarWidget({
    super.key,
    required this.controller,
    this.onClear,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search files...',
        prefixIcon: const Icon(Icons.search),
        // زر المسح يظهر فقط إذا كان هناك نص مكتوب
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  controller.clear();
                  onClear?.call();
                },
              )
            : null,
        // تصميم حدود شريط البحث
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
