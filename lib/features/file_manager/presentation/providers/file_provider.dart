import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/file_system_entity.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/models/file_item.dart';
import '../../data/models/folder_item.dart';

// أنواع الترتيب المتاحة
enum SortBy { name, date, size }

// مزود خدمة إدارة الملفات - المسؤول عن منطق العمل وتحديث الواجهة
class FileProvider with ChangeNotifier {
  final FileRepository _repository = FileRepository(); // المرجع للمستودع (Repository)
  List<FileSystemEntity> _items = []; // قائمة الملفات والمجلدات الحالية
  bool _isLoading = false; // حالة التحميل
  double _uploadProgress = 0.0; // نسبة تقدم الرفع
  String _searchQuery = ''; // نص البحث
  String? _filterType; // نوع التصفية (صور، مستندات، مجلدات)
  DateTimeRange? _filterDateRange; // تصفية حسب التاريخ
  RangeValues? _filterSizeRange; // تصفية حسب الحجم
  
  SortBy _sortBy = SortBy.name; // نوع الترتيب الافتراضي
  bool _sortAscending = true; // ترتيب تصاعدي أو تنازلي
  
  StreamSubscription? _subscription; // اشتراك لمراقبة التغييرات في قاعدة البيانات

  // الحصول على القائمة المصفاة والمرتبة لعرضها في الواجهة
  List<FileSystemEntity> get items {
    Iterable<FileSystemEntity> filtered = _items;
    
    // منطق البحث بالاسم
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((item) =>
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()));
    }
    
    // منطق التصفية حسب النوع
    if (_filterType != null) {
      if (_filterType == 'folder') {
        filtered = filtered.whereType<FolderItem>();
      } else if (_filterType == 'image') {
        filtered = filtered.where((item) => item is FileItem && ['jpg', 'jpeg', 'png', 'gif'].contains(item.extension.toLowerCase()));
      } else if (_filterType == 'document') {
        filtered = filtered.where((item) => item is FileItem && ['pdf', 'doc', 'docx', 'txt'].contains(item.extension.toLowerCase()));
      }
    }
    
    // التصفية حسب التاريخ
    if (_filterDateRange != null) {
      filtered = filtered.where((item) => 
        item.createdAt.isAfter(_filterDateRange!.start) && 
        item.createdAt.isBefore(_filterDateRange!.end.add(const Duration(days: 1))));
    }
    
    // التصفية حسب الحجم
    if (_filterSizeRange != null) {
      filtered = filtered.where((item) {
        if (item is FileItem) {
          final sizeKB = item.size / 1024;
          return sizeKB >= _filterSizeRange!.start && sizeKB <= _filterSizeRange!.end;
        }
        return true;
      });
    }

    // منطق الترتيب (الاسم، التاريخ، الحجم)
    List<FileSystemEntity> sortedList = filtered.toList();
    sortedList.sort((a, b) {
      int comparison = 0;
      switch (_sortBy) {
        case SortBy.name:
          comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          break;
        case SortBy.date:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case SortBy.size:
          final sizeA = a is FileItem ? a.size : 0;
          final sizeB = b is FileItem ? b.size : 0;
          comparison = sizeA.compareTo(sizeB);
          break;
      }
      return _sortAscending ? comparison : -comparison;
    });
    
    return sortedList;
  }

  bool get isLoading => _isLoading;
  double get uploadProgress => _uploadProgress;
  SortBy get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  // الحصول على Stream للملفات في مسار معين (يستخدم في الـ StreamBuilder)
  Stream<List<FileSystemEntity>> getFilesStream(String path) {
    return _repository.getFiles(path);
  }

  // جلب الملفات من مسار معين ومراقبة التغييرات (Real-time)
  void fetchFiles(String path) {

    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.getFiles(path).listen(
      (newItems) async {
        _items = await _updateFolderCounts(newItems);
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
        debugPrint('Error fetching files: $error');
      },
    );
  }

  // جلب الملفات المميزة بنجمة
  void fetchStarred() {
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.getStarredFiles().listen(
      (newItems) async {
        _items = await _updateFolderCounts(newItems);
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
        debugPrint('Error fetching starred: $error');
      },
    );
  }

  // جلب الملفات الموجودة في سلة المحذوفات
  void fetchTrash() {
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.getTrashFiles().listen(
      (newItems) async {
        _items = await _updateFolderCounts(newItems);
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
        debugPrint('Error fetching trash: $error');
      },
    );
  }

  // جلب الملفات المضافة حديثاً
  void fetchRecent() {
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.getRecentFiles().listen(
      (newItems) async {
        _items = await _updateFolderCounts(newItems);
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
        debugPrint('Error fetching recent: $error');
      },
    );
  }

  // تحديث عدد العناصر داخل كل مجلد
  Future<List<FileSystemEntity>> _updateFolderCounts(List<FileSystemEntity> items) async {
    List<FileSystemEntity> updatedItems = [];
    for (var item in items) {
      if (item is FolderItem) {
        final count = await _repository.getItemCount(item.path);
        updatedItems.add(item.copyWith(itemCount: count));
      } else {
        updatedItems.add(item);
      }
    }
    return updatedItems;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  // تحديث نص البحث
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // تعيين الفلاتر
  void setFilters({String? type, DateTimeRange? dateRange, RangeValues? sizeRange}) {
    _filterType = type;
    _filterDateRange = dateRange;
    _filterSizeRange = sizeRange;
    notifyListeners();
  }

  // مسح الفلاتر
  void clearFilters() {
    _filterType = null;
    _filterDateRange = null;
    _filterSizeRange = null;
    notifyListeners();
  }

  // تعيين نوع الترتيب
  void setSort(SortBy by, bool ascending) {
    _sortBy = by;
    _sortAscending = ascending;
    notifyListeners();
  }

  // الحصول على إحصائيات التخزين (كم حجم الصور، المستندات، إلخ)
  Map<String, double> getStorageStats() {
    double images = 0;
    double documents = 0;
    double others = 0;
    
    for (var item in _items) {
      if (item is FileItem) {
        final ext = item.extension.toLowerCase();
        if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) {
          images += item.size;
        } else if (['pdf', 'doc', 'docx', 'txt'].contains(ext)) {
          documents += item.size;
        } else {
          others += item.size;
        }
      }
    }
    
    return {
      'Images': images,
      'Documents': documents,
      'Others': others,
      'Total': images + documents + others,
    };
  }

  // إنشاء مجلد جديد
  Future<void> createFolder(FolderItem folder) async {
    await _repository.addFolder(folder);
  }

  // رفع ملف جديد مع معالجة الصور (ضغط وتصغير)
  Future<void> uploadFile({
    required String name,
    required String path,
    required int size,
    required String extension,
    Uint8List? bytes,
  }) async {
    _isLoading = true;
    _uploadProgress = 0.0;
    notifyListeners();
    try {
      // محاكاة تقدم الرفع لتحسين تجربة المستخدم
      for (int i = 1; i <= 5; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        _uploadProgress = i * 0.2;
        notifyListeners();
      }

      final now = DateTime.now();
      Uint8List? finalBytes = bytes;
      int finalSize = size;
      String finalExtension = extension;

      // ضغط الصور إذا كانت كبيرة الحجم
      if (finalBytes != null && ['jpg', 'jpeg', 'png'].contains(finalExtension.toLowerCase())) {
        final decodedImage = img.decodeImage(finalBytes);
        if (decodedImage != null) {
          img.Image resized = decodedImage;
          if (decodedImage.width > 1200 || decodedImage.height > 1200) {
            resized = img.copyResize(
              decodedImage,
              width: decodedImage.width > decodedImage.height ? 1200 : null,
              height: decodedImage.height >= decodedImage.width ? 1200 : null,
            );
          }
          
          final compressed = img.encodeJpg(resized, quality: 75);
          finalBytes = Uint8List.fromList(compressed);
          finalSize = finalBytes.length;
          finalExtension = 'jpg';
        }
      }

      // تحويل الملف إلى Base64 لتخزينه (في هذا الإصدار البسيط)
      final String base64Data = finalBytes != null 
        ? 'data:image/${finalExtension == 'jpg' ? 'jpeg' : finalExtension};base64,${base64Encode(finalBytes)}' 
        : '';
      
      final fileItem = FileItem(
        id: const Uuid().v4(),
        name: name,
        path: path == '/' ? '/$name' : '$path/$name',
        parentPath: path,
        createdAt: now,
        modifiedAt: now,
        size: finalSize,
        extension: finalExtension,
        url: base64Data,
      );
      await _repository.addFile(fileItem);
    } catch (e) {
      debugPrint('Error uploading file: $e');
    } finally {
      _isLoading = false;
      _uploadProgress = 0.0;
      notifyListeners();
    }
  }

  // تمييز ملف بنجمة أو إلغاؤه
  Future<void> toggleStar(String id, bool isStarred) async {
    await _repository.toggleStar(id, isStarred);
  }

  // نقل ملف إلى سلة المحذوفات
  Future<void> moveToTrash(String id) async {
    await _repository.moveToTrash(id);
  }

  // استعادة ملف من سلة المحذوفات
  Future<void> restoreFromTrash(String id) async {
    await _repository.restoreFromTrash(id);
  }

  // حذف ملف نهائياً
  Future<void> deletePermanently(String id) async {
    await _repository.deleteItemPermanently(id);
  }

  // إفراغ سلة المحذوفات
  Future<void> emptyTrash() async {
    await _repository.emptyTrash();
  }

  // إعادة تسمية ملف أو مجلد
  Future<void> renameItem(FileSystemEntity item, String newName) async {
    final now = DateTime.now();
    final Map<String, dynamic> updates = {
      'name': newName,
      'modifiedAt': now.toIso8601String(),
    };
    
    if (item is FileItem) {
      final newPath = item.parentPath == '/' ? '/$newName' : '${item.parentPath}/$newName';
      updates['path'] = newPath;
    }
    
    await _repository.updateItem(item.id, updates);
  }

  // تحديث لون أو إيموجي المجلد
  Future<void> updateFolderCustomization(String id, {int? color, String? emoji}) async {
    final Map<String, dynamic> updates = {
      'modifiedAt': DateTime.now().toIso8601String(),
    };
    if (color != null) updates['color'] = color;
    if (emoji != null) updates['emoji'] = emoji;
    
    await _repository.updateItem(id, updates);
  }

  // حذف عنصر (نقل إلى السلة)
  Future<void> deleteItem(String id) async {
    await moveToTrash(id);
  }

  // تمييز عدة عناصر بنجمة أو إلغاؤه
  Future<void> toggleStarMultipleItems(List<String> ids, bool isStarred) async {
    for (final id in ids) {
      await toggleStar(id, isStarred);
    }
  }

  // حذف عدة عناصر معاً
  Future<void> deleteMultipleItems(List<String> ids) async {

    for (final id in ids) {
      await moveToTrash(id);
    }
  }

  // نقل عدة عناصر معاً
  Future<void> moveMultipleItems(List<String> ids, String targetParentPath) async {
    final itemsToMove = _items.where((item) => ids.contains(item.id)).toList();
    for (final item in itemsToMove) {
      await moveItem(item, targetParentPath);
    }
  }

  // نقل عنصر إلى مجلد آخر
  Future<void> moveItem(FileSystemEntity item, String targetParentPath) async {
    final now = DateTime.now();
    final Map<String, dynamic> updates = {
      'parentPath': targetParentPath,
      'modifiedAt': now.toIso8601String(),
    };
    
    final newPath = targetParentPath == '/' ? '/${item.name}' : '$targetParentPath/${item.name}';
    updates['path'] = newPath;
    
    await _repository.updateItem(item.id, updates);
  }

  // مشاركة ملف
  Future<void> shareItem(String id) async {
    await Share.share('Check out this item from my File Manager!');
  }
}

