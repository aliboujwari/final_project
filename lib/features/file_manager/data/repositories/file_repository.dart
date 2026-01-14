import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:final_project/features/file_manager/data/models/file_item.dart';
import 'package:final_project/features/file_manager/data/models/folder_item.dart';
import 'package:final_project/features/file_manager/domain/entities/file_system_entity.dart';

// مستودع الملفات - المسؤول عن التواصل المباشر مع قاعدة بيانات Firebase
class FileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; // مرجع لقاعدة البيانات
  final FirebaseAuth _auth = FirebaseAuth.instance; // مرجع لخدمة المصادقة

  // الحصول على معرف المستخدم الحالي
  String get _userId => _auth.currentUser?.uid ?? '';

  // الوصول إلى مجموعة الملفات الخاصة بالمستخدم الحالي في Firestore
  CollectionReference get _filesCollection =>
      _firestore.collection('users').doc(_userId).collection('files');

  // جلب الملفات والمجلدات من مسار معين
  Stream<List<FileSystemEntity>> getFiles(String parentPath) {
    final normalizedParentPath = parentPath == '' || parentPath == 'Home' ? '/' : parentPath;
    return _filesCollection
        .snapshots() // مراقبة التغييرات لحظياً
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        // تحويل البيانات من JSON إلى كائنات Dart (Models)
        if (data['type'] == 'folder') {
          return FolderItem.fromJson(data);
        } else {
          return FileItem.fromJson(data);
        }
      }).where((item) {
        // تصفية العناصر لتناسب المسار الحالي والتأكد أنها ليست محذوفة
        final itemParentPath = item.parentPath == '' ? '/' : item.parentPath;
        return itemParentPath == normalizedParentPath && !item.isDeleted;
      }).toList();
    });
  }

  // جلب الملفات المميزة بنجمة
  Stream<List<FileSystemEntity>> getStarredFiles() {
    return _filesCollection
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['type'] == 'folder') {
          return FolderItem.fromJson(data);
        } else {
          return FileItem.fromJson(data);
        }
      }).where((item) => item.isStarred && !item.isDeleted).toList();
    });
  }

  // جلب الملفات الموجودة في سلة المحذوفات
  Stream<List<FileSystemEntity>> getTrashFiles() {
    return _filesCollection
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['type'] == 'folder') {
          return FolderItem.fromJson(data);
        } else {
          return FileItem.fromJson(data);
        }
      }).where((item) => item.isDeleted).toList();
    });
  }

  // جلب أحدث 20 ملفاً تم تعديلهم
  Stream<List<FileSystemEntity>> getRecentFiles() {
    return _filesCollection
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['type'] == 'folder') {
          return FolderItem.fromJson(data);
        } else {
          return FileItem.fromJson(data);
        }
      }).where((item) => !item.isDeleted).toList();

      // ترتيب الملفات حسب تاريخ التعديل (الأحدث أولاً)
      items.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return items.take(20).toList();
    });
  }

  // إضافة مجلد جديد إلى Firestore
  Future<void> addFolder(FolderItem folder) async {
    await _filesCollection.doc(folder.id).set(folder.toJson());
  }

  // إضافة ملف جديد إلى Firestore
  Future<void> addFile(FileItem file) async {
    await _filesCollection.doc(file.id).set(file.toJson());
  }

  // تحويل الملف إلى تنسيق Base64 (للعرض المباشر)
  Future<String> uploadFile(Uint8List? fileBytes, String fileName) async {
    if (fileBytes == null) return '';
    
    final String extension = fileName.split('.').last.toLowerCase();
    String mimeType = 'application/octet-stream';
    
    if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
      mimeType = 'image/$extension';
      if (extension == 'jpg') mimeType = 'image/jpeg';
    } else if (extension == 'pdf') {
      mimeType = 'application/pdf';
    } else if (extension == 'txt') {
      mimeType = 'text/plain';
    }

    final base64String = base64Encode(fileBytes);
    return 'data:$mimeType;base64,$base64String';
  }

  // حذف عنصر نهائياً من قاعدة البيانات
  Future<void> deleteItemPermanently(String id) async {
    await _filesCollection.doc(id).delete();
  }

  // نقل عنصر إلى سلة المحذوفات (تغيير حالة isDeleted فقط)
  Future<void> moveToTrash(String id) async {
    await _filesCollection.doc(id).update({'isDeleted': true});
  }

  // استعادة عنصر من سلة المحذوفات
  Future<void> restoreFromTrash(String id) async {
    await _filesCollection.doc(id).update({'isDeleted': false});
  }

  // تغيير حالة التمييز بنجمة
  Future<void> toggleStar(String id, bool isStarred) async {
    await _filesCollection.doc(id).update({'isStarred': isStarred});
  }

  // إفراغ سلة المحذوفات بالكامل باستخدام Batch (لحذف عدة عناصر دفعة واحدة)
  Future<void> emptyTrash() async {
    final snapshot = await _filesCollection.where('isDeleted', isEqualTo: true).get();
    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // تحديث بيانات عنصر معين (مثل الاسم أو اللون)
  Future<void> updateItem(String id, Map<String, dynamic> data) async {
    await _filesCollection.doc(id).update(data);
  }

  // حساب عدد العناصر داخل مجلد معين
  Future<int> getItemCount(String parentPath) async {
    final normalizedParentPath = parentPath == '' || parentPath == 'Home' ? '/' : parentPath;
    final snapshot = await _filesCollection.get();
    return snapshot.docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final itemParentPath = (data['parentPath'] as String?) ?? '/';
      final normalizedItemParentPath = itemParentPath == '' ? '/' : itemParentPath;
      return normalizedItemParentPath == normalizedParentPath && data['isDeleted'] == false;
    }).length;
  }
}



