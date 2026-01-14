import '../../domain/entities/file_system_entity.dart';

// نموذج (FolderItem): يمثل مجلداً (Folder) في نظام إدارة الملفات
// يرث من (FileSystemEntity) ليحصل على الخصائص الأساسية مثل الاسم، المسار، وتاريخ الإنشاء
class FolderItem extends FileSystemEntity {
  final int itemCount; // عدد العناصر (ملفات ومجلدات) الموجودة داخل هذا المجلد
  final int? color; // القيمة العددية للون المخصص للمجلد (اختياري)
  final String? emoji; // الرمز التعبيري (Emoji) المخصص لتمييز المجلد (اختياري)

  const FolderItem({
    required super.id, // المعرف الفريد للمجلد في قاعدة البيانات
    required super.name, // اسم المجلد
    required super.path, // المسار الكامل للمجلد
    required super.parentPath, // مسار المجلد الأب الذي يحتوي على هذا المجلد
    required super.createdAt, // تاريخ إنشاء المجلد
    required super.modifiedAt, // تاريخ آخر تعديل (مثل تغيير الاسم أو اللون)
    this.itemCount = 0,
    super.isStarred, // هل المجلد مميز بنجمة؟
    super.isDeleted, // هل المجلد في سلة المحذوفات؟
    this.color,
    this.emoji,
  }) : super(type: FileSystemType.folder); // تحديد النوع كـ "مجلد" بشكل دائم لهذا الكائن

  // دالة المصنع (fromJson): تحول البيانات القادمة من Firebase (Map) إلى كائن برمجى (FolderItem)
  factory FolderItem.fromJson(Map<String, dynamic> json) {
    return FolderItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'مجلد بدون اسم',
      path: (json['path'] as String?) ?? '',
      parentPath: (json['parentPath'] as String?) ?? '/',
      // تحويل النص الزمني إلى كائن DateTime
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String) 
          : DateTime.now(),
      modifiedAt: json['modifiedAt'] != null 
          ? DateTime.parse(json['modifiedAt'] as String) 
          : DateTime.now(),
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      isStarred: (json['isStarred'] as bool?) ?? false,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      color: (json['color'] as num?)?.toInt(),
      emoji: json['emoji'] as String?,
    );
  }

  // دالة (toJson): تحول كائن المجلد إلى صيغة Map ليتم تخزينه في Firebase Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'parentPath': parentPath,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
      'itemCount': itemCount,
      'type': 'folder', // تخزين النوع كمجلد في قاعدة البيانات
      'isStarred': isStarred,
      'isDeleted': isDeleted,
      'color': color,
      'emoji': emoji,
    };
  }

  // دالة (copyWith): تسمح بإنشاء نسخة جديدة من المجلد مع تغيير بعض القيم فقط
  // تُستخدم بكثرة عند تحديث حالة الواجهة (State Management)
  FolderItem copyWith({
    String? name,
    int? itemCount,
    bool? isStarred,
    bool? isDeleted,
    DateTime? modifiedAt,
    int? color,
    String? emoji,
  }) {
    return FolderItem(
      id: id,
      name: name ?? this.name,
      path: path,
      parentPath: parentPath,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      itemCount: itemCount ?? this.itemCount,
      isStarred: isStarred ?? this.isStarred,
      isDeleted: isDeleted ?? this.isDeleted,
      color: color ?? this.color,
      emoji: emoji ?? this.emoji,
    );
  }

  @override
  // تحديد الخصائص التي يتم بناءً عليها مقارنة مجلدين ببعضهما
  List<Object?> get props => [...super.props, itemCount, color, emoji];
}
