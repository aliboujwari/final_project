import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'package:final_project/features/file_manager/data/models/file_item.dart';

// ويدجت عرض الملف كبطاقة في شبكة (Grid)
class FileCard extends StatelessWidget {
  final FileItem file; // بيانات الملف
  final VoidCallback? onTap; // دالة عند الضغط
  final VoidCallback? onDelete; // دالة الحذف
  final VoidCallback? onShare; // دالة المشاركة
  final VoidCallback? onToggleStar; // دالة التمييز بنجمة
  final VoidCallback? onRename; // دالة إعادة التسمية
  final VoidCallback? onMove; // دالة النقل
  final VoidCallback? onDetails; // دالة عرض التفاصيل
  final bool isSelected; // هل الملف مختار حالياً؟
  final VoidCallback? onLongPress; // دالة عند الضغط المطول

  const FileCard({
    super.key,
    required this.file,
    this.onTap,
    this.onDelete,
    this.onShare,
    this.onToggleStar,
    this.onRename,
    this.onMove,
    this.onDetails,
    this.isSelected = false,
    this.onLongPress,
  });

  // التحقق مما إذا كان الملف صورة لعرض معاينة لها
  bool get _isImage => ['jpg', 'jpeg', 'png', 'gif'].contains(file.extension.toLowerCase());

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected 
            ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // عرض معاينة الصورة أو أيقونة الملف
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _isImage
                            ? _buildThumbnail(file.url, file.id, context)
                            : Icon(
                                Icons.insert_drive_file_rounded,
                                size: 32,
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                              ),
                      ),
                    ),
                    // علامة الاختيار عند التحديد المتعدد
                    if (isSelected)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 24,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      )
                    // أيقونة النجمة إذا كان الملف مميزاً
                    else if (file.isStarred)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                        ),
                      ),
                    // قائمة الخيارات (تظهر فقط إذا لم يكن الملف مختاراً في التحديد المتعدد)
                    if (!isSelected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: PopupMenuButton<String>(
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.more_vert_rounded, size: 14, color: Colors.white),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onSelected: (value) {
                          if (value == 'share') onShare?.call();
                          if (value == 'delete') onDelete?.call();
                          if (value == 'star') onToggleStar?.call();
                          if (value == 'rename') onRename?.call();
                          if (value == 'move') onMove?.call();
                          if (value == 'details') onDetails?.call();
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'star',
                            child: Row(
                              children: [
                                Icon(
                                  file.isStarred ? Icons.star_rounded : Icons.star_outline_rounded,
                                  size: 16,
                                  color: file.isStarred ? Colors.amber : null,
                                ),
                                const SizedBox(width: 8),
                                Text(file.isStarred ? 'Unstar' : 'Star', style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'share',
                            child: Row(
                              children: [
                                Icon(Icons.share_rounded, size: 16),
                                SizedBox(width: 8),
                                Text('Share', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'move',
                            child: Row(
                              children: [
                                Icon(Icons.drive_file_move_rounded, size: 16),
                                SizedBox(width: 8),
                                Text('Move', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'details',
                            child: Row(
                              children: [
                                Icon(Icons.info_outline_rounded, size: 16),
                                SizedBox(width: 8),
                                Text('Details', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete', style: TextStyle(color: Colors.red, fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // اسم الملف
              Text(
                file.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              // حجم الملف
              Text(
                '${(file.size / 1024).toStringAsFixed(1)} KB',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // بناء الصورة المصغرة (Thumbnail) للملف
  Widget _buildThumbnail(String url, String id, BuildContext context) {
    if (url.startsWith('data:image')) {
      try {
        final base64Data = url.split(',').last;
        return Image.memory(
          base64Decode(base64Data),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildErrorIcon(context),
        );
      } catch (e) {
        return _buildErrorIcon(context);
      }
    }
    
    return CachedNetworkImage(
      imageUrl: url.isNotEmpty ? url : 'https://picsum.photos/seed/$id/200',
      placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (context, url, error) => _buildErrorIcon(context),
      fit: BoxFit.cover,
    );
  }

  // أيقونة افتراضية في حال فشل تحميل الصورة
  Widget _buildErrorIcon(BuildContext context) {
    return Icon(
      Icons.insert_drive_file_rounded,
      size: 32,
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
    );
  }
}
