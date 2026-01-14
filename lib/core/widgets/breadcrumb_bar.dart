import 'package:flutter/material.dart';

// ويدجت شريط المسار - يوضح للمستخدم مكانه الحالي داخل المجلدات ويسمح له بالعودة للخلف
class BreadcrumbBar extends StatelessWidget {
  final List<String> pathSegments; // قائمة بأسماء المجلدات في المسار الحالي
  final Function(int index) onBreadcrumbTap; // دالة تُنفذ عند الضغط على أحد أجزاء المسار

  const BreadcrumbBar({
    super.key,
    required this.pathSegments,
    required this.onBreadcrumbTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: pathSegments.length,
        // الفاصل بين أسماء المجلدات (أيقونة السهم)
        separatorBuilder: (context, index) => Icon(
          Icons.chevron_right,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        itemBuilder: (context, index) {
          final isLast = index == pathSegments.length - 1; // هل هذا هو المجلد الحالي؟
          return InkWell(
            onTap: isLast ? null : () => onBreadcrumbTap(index), // لا يمكن الضغط على المجلد الحالي
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Text(
                  pathSegments[index],
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
                        color: isLast
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
