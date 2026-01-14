import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as Math;
import '../../features/file_manager/data/models/file_item.dart';
import '../../features/file_manager/data/models/folder_item.dart';
import '../../features/file_manager/domain/entities/file_system_entity.dart';

// ويدجت عرض العنصر (ملف أو مجلد) كسطر في قائمة
class FileListTile extends StatelessWidget {
  final FileSystemEntity item; // العنصر المراد عرضه
  final bool isSelected; // هل العنصر مختار حالياً؟
  final VoidCallback onTap; // دالة عند الضغط البسيط
  final VoidCallback onLongPress; // دالة عند الضغط المطول
  final VoidCallback onDelete; // دالة الحذف
  final VoidCallback onRename; // دالة إعادة التسمية
  final VoidCallback onMove; // دالة النقل
  final VoidCallback onDetails; // دالة عرض التفاصيل
  final VoidCallback? onCustomize; // دالة تخصيص المجلد
  final VoidCallback? onShare; // دالة المشاركة
  final VoidCallback onToggleStar; // دالة التمييز بنجمة

  const FileListTile({
    super.key,
    required this.item,
    this.isSelected = false,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
    required this.onRename,
    required this.onMove,
    required this.onDetails,
    this.onCustomize,
    this.onShare,
    required this.onToggleStar,
  });

  @override
  Widget build(BuildContext context) {
    final isFolder = item is FolderItem;
    final folder = isFolder ? item as FolderItem : null;
    final file = !isFolder ? item as FileItem : null;

    return Card(
      elevation: 0,
      // تغيير لون البطاقة إذا كانت مختارة
      color: isSelected 
        ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5)
        : Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected 
          ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
          : BorderSide.none,
      ),
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        // أيقونة العنصر (مجلد أو نوع الملف)
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isFolder 
              ? (folder!.color != null ? Color(folder.color!).withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1))
              : Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: isFolder 
              ? (folder!.emoji != null && folder.emoji!.isNotEmpty 
                  ? Text(folder.emoji!, style: const TextStyle(fontSize: 24))
                  : Icon(Icons.folder_rounded, color: folder.color != null ? Color(folder.color!) : Colors.blue, size: 28))
              : Icon(_getFileIcon(file!.extension), color: Colors.orange, size: 28),
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // تفاصيل إضافية (عدد العناصر للمجلد أو حجم الملف)
        subtitle: Text(
          isFolder 
            ? '${folder!.itemCount} items • ${DateFormat('MMM dd').format(item.modifiedAt)}'
            : '${_formatSize(file!.size)} • ${DateFormat('MMM dd').format(item.modifiedAt)}',
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        // أزرار التحكم (نجمة وقائمة الخيارات)
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                item.isStarred ? Icons.star_rounded : Icons.star_outline_rounded,
                color: item.isStarred ? Colors.amber : null,
                size: 20,
              ),
              onPressed: onToggleStar,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onSelected: (value) {
                switch (value) {
                  case 'rename': onRename(); break;
                  case 'move': onMove(); break;
                  case 'details': onDetails(); break;
                  case 'customize': onCustomize?.call(); break;
                  case 'share': onShare?.call(); break;
                  case 'delete': onDelete(); break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'rename', child: ListTile(leading: Icon(Icons.edit_rounded), title: Text('Rename'), dense: true)),
                const PopupMenuItem(value: 'move', child: ListTile(leading: Icon(Icons.drive_file_move_rounded), title: Text('Move'), dense: true)),
                const PopupMenuItem(value: 'details', child: ListTile(leading: Icon(Icons.info_outline_rounded), title: Text('Details'), dense: true)),
                if (isFolder)
                  const PopupMenuItem(value: 'customize', child: ListTile(leading: Icon(Icons.palette_rounded), title: Text('Customize'), dense: true)),
                const PopupMenuItem(value: 'share', child: ListTile(leading: Icon(Icons.share_rounded), title: Text('Share'), dense: true)),
                const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline_rounded, color: Colors.red), title: Text('Delete', style: TextStyle(color: Colors.red)), dense: true)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // الحصول على أيقونة مناسبة بناءً على امتداد الملف
  IconData _getFileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg': case 'jpeg': case 'png': case 'gif': return Icons.image_rounded;
      case 'pdf': return Icons.picture_as_pdf_rounded;
      case 'doc': case 'docx': return Icons.description_rounded;
      case 'txt': return Icons.text_snippet_rounded;
      case 'zip': case 'rar': return Icons.archive_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  // تنسيق حجم الملف للعرض
  String _formatSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (bytes > 0) ? (Math.log(bytes) / Math.log(1024)).floor() : 0;
    return ((bytes / Math.pow(1024, i)).toStringAsFixed(1)) + ' ' + suffixes[i];
  }
}
