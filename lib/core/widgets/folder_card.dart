import 'package:flutter/material.dart';
import '../../features/file_manager/data/models/folder_item.dart';

// ويدجت (FolderCard): المسؤول عن عرض المجلد كبطاقة أنيقة في واجهة الشبكة (Grid View)
// يتميز هذا الويدجت بدعمه للألوان المخصصة، الإيموجي، وحالات الاختيار المتعدد
class FolderCard extends StatelessWidget {
  final FolderItem folder; // الكائن الذي يحتوي على بيانات المجلد (الاسم، المسار، اللون، إلخ)
  final VoidCallback? onTap; // وظيفة يتم تنفيذها عند النقر العادي على المجلد (فتح المجلد)
  final VoidCallback? onDelete; // وظيفة يتم تنفيذها عند اختيار "حذف" من القائمة
  final VoidCallback? onShare; // وظيفة يتم تنفيذها عند اختيار "مشاركة"
  final VoidCallback? onToggleStar; // وظيفة تبديل حالة النجمة (إضافة/إزالة من المفضلة)
  final VoidCallback? onRename; // وظيفة لتغيير اسم المجلد
  final VoidCallback? onMove; // وظيفة لنقل المجلد إلى مكان آخر
  final VoidCallback? onDetails; // وظيفة لعرض تفاصيل المجلد (الحجم، التاريخ، إلخ)
  final VoidCallback? onCustomize; // وظيفة لتغيير مظهر المجلد (اللون والأيقونة التعبيرية)
  final bool isSelected; // متغير منطقي يحدد ما إذا كان المجلد مختاراً في وضع "الاختيار المتعدد"
  final VoidCallback? onLongPress; // وظيفة يتم تنفيذها عند الضغط المطول (تفعيل وضع الاختيار)

  const FolderCard({
    super.key,
    required this.folder,
    this.onTap,
    this.onDelete,
    this.onShare,
    this.onToggleStar,
    this.onRename,
    this.onMove,
    this.onDetails,
    this.onCustomize,
    this.isSelected = false,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // التحقق مما إذا كان المستخدم قد اختار لوناً مخصصاً لهذا المجلد
    final bool hasCustomColor = folder.color != null;
    
    // منطق تحديد الألوان (Logic):
    // 1. baseColor: اللون الأساسي للمجلد (إما اللون المخصص أو لون السطح الافتراضي للنظام)
    final Color baseColor = hasCustomColor ? Color(folder.color!) : Theme.of(context).colorScheme.surface;
    
    // 2. backgroundColor: لون خلفية البطاقة (يتغير إذا كان المجلد مختاراً لتمييزه)
    final Color backgroundColor = isSelected 
        ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.8)
        : baseColor;
        
    // 3. contentColor: لون النصوص والأيقونات داخل البطاقة (يجب أن يكون متناسقاً مع الخلفية)
    final Color contentColor = isSelected 
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : (hasCustomColor ? Colors.white : Theme.of(context).colorScheme.onSurface);

    return Container(
      // تصميم الحاوية الخارجية للبطاقة
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16), // حواف دائرية ناعمة
        border: Border.all(
          // تغيير لون الحدود عند الاختيار أو إذا كان هناك لون مخصص
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : (hasCustomColor 
                  ? Color(folder.color!).withValues(alpha: 0.5)
                  : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
          width: isSelected ? 2 : 1, // زيادة سمك الحدود عند الاختيار
        ),
      ),
      child: InkWell(
        // إضافة تأثير النقر (Ripple Effect)
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الصف العلوي: يحتوي على الأيقونة/الإيموجي وزر القائمة الجانبية
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Stack(
                    children: [
                      // عرض المحتوى البصري للمجلد (أيقونة اختيار، إيموجي، أو أيقونة مجلد افتراضية)
                      if (isSelected)
                        Icon(
                          Icons.check_circle_rounded, // أيقونة الصح عند الاختيار
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      else if (folder.emoji != null && folder.emoji!.isNotEmpty)
                        Text(
                          folder.emoji!, // عرض الإيموجي المخصص للمجلد
                          style: const TextStyle(fontSize: 28),
                        )
                      else
                        Icon(
                          Icons.folder_rounded, // أيقونة المجلد الافتراضية
                          size: 32,
                          color: hasCustomColor 
                              ? Colors.white.withValues(alpha: 0.8)
                              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                        ),
                      // أيقونة النجمة الصغيرة (تظهر فقط إذا كان المجلد في المفضلة وغير مختار)
                      if (folder.isStarred && !isSelected)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Colors.amber,
                          ),
                        ),
                    ],
                  ),
                  
                  // زر القائمة المنبثقة (PopupMenu): يظهر فقط عندما لا يكون المجلد مختاراً
                  if (!isSelected)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded, // أيقونة النقاط الثلاث الرأسية
                      size: 18,
                      color: hasCustomColor ? Colors.white70 : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onSelected: (value) {
                      // تنفيذ الوظيفة المناسبة بناءً على الخيار المختار
                      if (value == 'share') onShare?.call();
                      if (value == 'delete') onDelete?.call();
                      if (value == 'star') onToggleStar?.call();
                      if (value == 'rename') onRename?.call();
                      if (value == 'move') onMove?.call();
                      if (value == 'details') onDetails?.call();
                      if (value == 'customize') onCustomize?.call();
                    },
                    itemBuilder: (context) => [
                      // خيار التمييز بنجمة (إضافة/إزالة من المفضلة)
                      PopupMenuItem(
                        value: 'star',
                        child: Row(
                          children: [
                            Icon(
                              folder.isStarred ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 16,
                              color: folder.isStarred ? Colors.amber : null,
                            ),
                            const SizedBox(width: 8),
                            Text(folder.isStarred ? 'إلغاء التمييز' : 'تمييز بنجمة', style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      // خيار المشاركة
                      const PopupMenuItem(
                        value: 'share',
                        child: Row(
                          children: [
                            Icon(Icons.share_rounded, size: 16),
                            SizedBox(width: 8),
                            Text('مشاركة', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      // خيار النقل
                      const PopupMenuItem(
                        value: 'move',
                        child: Row(
                          children: [
                            Icon(Icons.drive_file_move_rounded, size: 16),
                            SizedBox(width: 8),
                            Text('نقل إلى', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      // خيار عرض التفاصيل
                      const PopupMenuItem(
                        value: 'details',
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded, size: 16),
                            SizedBox(width: 8),
                            Text('التفاصيل', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      // خيار تخصيص المظهر (اللون والإيموجي)
                      const PopupMenuItem(
                        value: 'customize',
                        child: Row(
                          children: [
                            Icon(Icons.palette_outlined, size: 16),
                            SizedBox(width: 8),
                            Text('تخصيص المظهر', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      // خيار الحذف (باللون الأحمر للتحذير)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('حذف', style: TextStyle(color: Colors.red, fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(), // دفع النصوص إلى أسفل البطاقة
              
              // عرض اسم المجلد
              Text(
                folder.name,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: contentColor,
                    ),
                maxLines: 1, // عرض سطر واحد فقط
                overflow: TextOverflow.ellipsis, // إضافة نقاط (...) إذا كان الاسم طويلاً جداً
              ),
              const SizedBox(height: 2),
              
              // عرض عدد العناصر الموجودة داخل المجلد
              Text(
                '${folder.itemCount} عنصر',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)
                          : (hasCustomColor 
                              ? Colors.white.withValues(alpha: 0.7)
                              : Theme.of(context).colorScheme.onSurfaceVariant),
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
