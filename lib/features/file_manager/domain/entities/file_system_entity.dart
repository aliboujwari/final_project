import 'package:equatable/equatable.dart';

// أنواع الكيانات في نظام الملفات: ملف أو مجلد
enum FileSystemType { file, folder }

// الكيان الأساسي لنظام الملفات (FileSystemEntity)
// هذا كائن مجرد (Abstract) يمثل الخصائص المشتركة بين الملفات والمجلدات
abstract class FileSystemEntity extends Equatable {
  final String id; // المعرف الفريد للكيان
  final String name; // اسم الملف أو المجلد
  final String path; // المسار الكامل
  final String parentPath; // مسار المجلد الأب
  final DateTime createdAt; // تاريخ الإنشاء
  final DateTime modifiedAt; // تاريخ آخر تعديل
  final FileSystemType type; // نوع الكيان (ملف أم مجلد)
  final bool isStarred; // هل الكيان مميز بنجمة؟
  final bool isDeleted; // هل الكيان موجود في سلة المحذوفات؟

  const FileSystemEntity({
    required this.id,
    required this.name,
    required this.path,
    required this.parentPath,
    required this.createdAt,
    required this.modifiedAt,
    required this.type,
    this.isStarred = false,
    this.isDeleted = false,
  });

  @override
  // الخصائص المستخدمة للمقارنة بين الكائنات (بفضل مكتبة Equatable)
  List<Object?> get props => [id, name, path, parentPath, createdAt, modifiedAt, type, isStarred, isDeleted];
}
