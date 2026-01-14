import '../../domain/entities/file_system_entity.dart';

// نموذج (FileItem): يمثل ملفاً حقيقياً في النظام (مثل صورة، مستند PDF، أو فيديو)
// يرث هذا النموذج من (FileSystemEntity) ليحصل على الخصائص المشتركة مثل الاسم والمسار
class FileItem extends FileSystemEntity {
  final int size; // حجم الملف مقدراً بالبايت (Bytes)
  final String extension; // امتداد الملف الذي يحدد نوعه (مثلاً: .jpg, .pdf, .mp4)
  final String url; // رابط الوصول للملف على الإنترنت (Firebase Storage) أو بياناته بصيغة Base64

  const FileItem({
    required super.id, // المعرف الفريد للملف في قاعدة البيانات
    required super.name, // اسم الملف الظاهر للمستخدم
    required super.path, // المسار الكامل للملف في النظام
    required super.parentPath, // مسار المجلد الذي يحتوي على هذا الملف
    required super.createdAt, // تاريخ وساعة إنشاء الملف
    required super.modifiedAt, // تاريخ وساعة آخر تعديل أجري على الملف
    required this.size,
    required this.extension,
    this.url = '',
    super.isStarred, // هل الملف مضاف للمفضلة (نجمة)؟
    super.isDeleted, // هل الملف موجود في سلة المحذوفات؟
  }) : super(type: FileSystemType.file); // تحديد النوع دائماً كـ "ملف" عند إنشاء هذا الكائن

  // دالة المصنع (fromJson): تُستخدم لتحويل البيانات القادمة من Firebase (Map/JSON) إلى كائن Dart
  // هذا ضروري لأن Firebase يرسل البيانات كنصوص وأرقام خام، ونحن نحتاج لتحويلها لكائنات برمجية
  factory FileItem.fromJson(Map<String, dynamic> json) {
    return FileItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'ملف بدون اسم',
      path: (json['path'] as String?) ?? '',
      parentPath: (json['parentPath'] as String?) ?? '/',
      // تحويل النص الزمني (ISO8601) إلى كائن DateTime في Dart
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String) 
          : DateTime.now(),
      modifiedAt: json['modifiedAt'] != null 
          ? DateTime.parse(json['modifiedAt'] as String) 
          : DateTime.now(),
      size: (json['size'] as num?)?.toInt() ?? 0,
      extension: (json['extension'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      isStarred: (json['isStarred'] as bool?) ?? false,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
    );
  }

  // دالة (toJson): تُستخدم لتحويل كائن Dart إلى صيغة Map (JSON) قبل إرساله وتخزينه في Firebase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'parentPath': parentPath,
      'createdAt': createdAt.toIso8601String(), // تحويل التاريخ لنص قياسي للتخزين
      'modifiedAt': modifiedAt.toIso8601String(),
      'size': size,
      'extension': extension,
      'url': url,
      'type': 'file', // تحديد النوع كملف في قاعدة البيانات
      'isStarred': isStarred,
      'isDeleted': isDeleted,
    };
  }

  // دالة (copyWith): تُستخدم لإنشاء نسخة جديدة من الملف مع تعديل بعض الخصائص فقط
  // هذا مفيد جداً في Flutter لأن الكائنات غالباً ما تكون غير قابلة للتغيير (Immutable)
  FileItem copyWith({
    String? name,
    bool? isStarred,
    bool? isDeleted,
    DateTime? modifiedAt,
  }) {
    return FileItem(
      id: id,
      name: name ?? this.name, // إذا لم نمرر اسماً جديداً، نستخدم الاسم الحالي
      path: path,
      parentPath: parentPath,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      size: size,
      extension: extension,
      url: this.url,
      isStarred: isStarred ?? this.isStarred,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  // الخصائص المستخدمة للمقارنة بين ملفين (للتأكد من أنهما نفس الملف)
  List<Object?> get props => [...super.props, size, extension, url];
}
