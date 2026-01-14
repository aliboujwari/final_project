import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:universal_html/html.dart' as html;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:final_project/features/file_manager/data/models/file_item.dart';
import 'package:final_project/features/file_manager/data/models/folder_item.dart';
import 'package:final_project/core/widgets/file_card.dart';
import 'package:final_project/core/widgets/folder_card.dart';
import 'package:final_project/core/widgets/breadcrumb_bar.dart';
import 'package:final_project/core/widgets/search_bar_widget.dart';
import 'package:final_project/features/file_manager/domain/entities/file_system_entity.dart';
import 'package:final_project/features/file_manager/presentation/providers/file_provider.dart';
import 'package:final_project/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:intl/intl.dart';
import 'package:final_project/core/widgets/file_list_tile.dart';
import 'package:final_project/core/theme/theme_provider.dart';


// الشاشة الرئيسية (HomeScreen): هي قلب التطبيق ومكان إدارة جميع الملفات والمجلدات
// تحتوي على منطق التنقل، البحث، العرض، والعمليات الأساسية مثل الرفع والحذف
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- متغيرات تتبع المسار (Path Tracking) ---
  // _pathSegments: قائمة بأسماء المجلدات المفتوحة حالياً (تُستخدم في شريط المسار العلوي)
  final List<String> _pathSegments = ['Home'];
  // _currentPath: النص البرمجي للمسار الحالي (مثلاً: /Documents/Work)
  String _currentPath = '/';
  
  // --- أدوات التحكم في الواجهة (UI Controls) ---
  final _searchController = TextEditingController(); // متحكم حقل البحث
  bool _isSearching = false; // هل المستخدم يقوم بالبحث حالياً؟
  bool _isGridView = true; // نمط العرض: true للشبكة (Grid)، false للقائمة (List)
  bool _isMultiSelectMode = false; // هل وضع "الاختيار المتعدد" مفعل؟
  final Set<String> _selectedIds = {}; // مجموعة تحتوي على معرفات (IDs) العناصر المختارة

  @override
  void initState() {
    super.initState();
    // جلب الملفات من قاعدة البيانات بمجرد بناء الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FileProvider>().fetchFiles(_currentPath);
    });
  }

  @override
  void dispose() {
    // تنظيف الذاكرة عند إغلاق الشاشة
    _searchController.dispose();
    super.dispose();
  }

  // دالة التنقل عبر شريط المسار (_onBreadcrumbTap):
  // تسمح للمستخدم بالرجوع لمجلد سابق بالضغط على اسمه في الشريط العلوي
  void _onBreadcrumbTap(int index) {
    setState(() {
      // حذف المجلدات التي تلي المجلد المختار في القائمة
      _pathSegments.removeRange(index + 1, _pathSegments.length);
      // تحديث المسار النصي
      _currentPath = index == 0 ? '/' : '/${_pathSegments.sublist(1).join('/')}';
    });
    // جلب ملفات المجلد الجديد
    context.read<FileProvider>().fetchFiles(_currentPath);
  }

  // دالة الدخول للمجلد (_onFolderTap):
  void _onFolderTap(FolderItem folder) {
    // إذا كان وضع الاختيار المتعدد مفعلاً، نقوم باختيار المجلد بدلاً من فتحه
    if (_isMultiSelectMode) {
      _toggleSelection(folder.id);
      return;
    }
    setState(() {
      _pathSegments.add(folder.name); // إضافة اسم المجلد لشريط المسار
      _currentPath = folder.path; // تحديث المسار الحالي
    });
    // جلب محتويات المجلد المفتوح
    context.read<FileProvider>().fetchFiles(_currentPath);
  }

  // دالة التعامل مع الملفات (_onFileTap):
  void _onFileTap(FileItem file) async {
    // إذا كان وضع الاختيار مفعلاً، نختار الملف فقط
    if (_isMultiSelectMode) {
      _toggleSelection(file.id);
      return;
    }
    
    // إذا كان للملف رابط (URL)، نقوم بمحاولة فتحه أو معاينته
    if (file.url.isNotEmpty) {
      // تحديد نوع الملف بناءً على الامتداد
      final bool isImage = ['jpg', 'jpeg', 'png', 'gif'].contains(file.extension.toLowerCase());
      final bool isText = ['txt', 'dart', 'js', 'html', 'css', 'json', 'md'].contains(file.extension.toLowerCase());
      
      if (isImage) {
        _showImagePreview(file); // عرض الصورة في نافذة منبثقة
      } else if (isText) {
        _showTextPreview(file); // عرض محتوى النص في نافذة منبثقة
      } else {
        // التعامل مع الملفات الأخرى (مثل PDF)
        final bool isPdf = file.extension.toLowerCase() == 'pdf';
        
        // إذا كان التطبيق يعمل على الويب وكان الملف PDF بصيغة Base64، نقوم بتحميله
        if (kIsWeb && isPdf && file.url.startsWith('data:')) {
          final anchor = html.AnchorElement(href: file.url)
            ..setAttribute('download', file.name)
            ..click();
          return;
        }

        // محاولة فتح الرابط في المتصفح أو التطبيق المناسب
        final url = Uri.parse(file.url);
        try {
          await launchUrl(url, mode: LaunchMode.platformDefault);
        } catch (e) {
          debugPrint('Error opening file: $e');
        }
      }
    }
  }


  // دالة معاينة الصور (_showImagePreview):
  // تفتح نافذة (Dialog) تعرض الصورة بشكل كامل مع زر إغلاق
  void _showImagePreview(FileItem file) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _buildImageFromUrl(file.url),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة بناء ويدجت الصورة (_buildImageFromUrl):
  // تتعامل مع الصور سواء كانت روابط إنترنت عادية أو بيانات مشفرة (Base64)
  Widget _buildImageFromUrl(String url) {
    if (url.startsWith('data:image')) {
      try {
        // استخراج البيانات المشفرة وتحويلها لصورة في الذاكرة
        final base64Data = url.split(',').last;
        return Image.memory(
          base64Decode(base64Data),
          fit: BoxFit.contain,
        );
      } catch (e) {
        return const Icon(Icons.broken_image_rounded, size: 64, color: Colors.red);
      }
    }
    // تحميل الصورة من رابط إنترنت
    return Image.network(
      url,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image_rounded, size: 64, color: Colors.red),
    );
  }

  // دالة اختيار ورفع الملفات (_pickAndUploadFile):
  // تفتح مستعرض ملفات الجهاز وتسمح للمستخدم باختيار ملف لرفعه
  Future<void> _pickAndUploadFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null) {
      final file = result.files.first;
      if (mounted) {
        // استدعاء دالة الرفع من Provider
        await context.read<FileProvider>().uploadFile(
              name: file.name,
              path: _currentPath,
              size: file.size,
              extension: file.extension ?? '',
              bytes: file.bytes,
            );
      }
    }
  }

  // دالة عرض خيارات الإضافة (_showAddOptions):
  // تظهر قائمة سفلية (BottomSheet) للاختيار بين إنشاء مجلد أو رفع ملف
  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // خيار إنشاء مجلد جديد
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.create_new_folder_rounded, color: Colors.blue),
              ),
              title: const Text('مجلد جديد', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('إنشاء مجلد لتنظيم ملفاتك'),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog();
              },
            ),
            const SizedBox(height: 12),
            // خيار رفع ملف
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.upload_file_rounded, color: Colors.orange),
              ),
              title: const Text('رفع ملف', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('إضافة صور أو مستندات من جهازك'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadFile();
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // دالة نافذة إنشاء المجلد (_showAddDialog):
  void _showAddDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مجلد جديد'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'أدخل اسم المجلد'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                final now = DateTime.now();
                // إنشاء كائن المجلد الجديد
                final folder = FolderItem(
                  id: const Uuid().v4(),
                  name: name,
                  path: _currentPath == '/' ? '/$name' : '$_currentPath/$name',
                  parentPath: _currentPath,
                  createdAt: now,
                  modifiedAt: now,
                );
                // حفظ المجلد في قاعدة البيانات عبر Provider
                context.read<FileProvider>().createFolder(folder);
                Navigator.pop(context);
              }
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  int _selectedIndex = 0; // تتبع القسم المختار (ملفاتي، الأخيرة، المميزة، المحذوفات)

  @override
  Widget build(BuildContext context) {
    // الوصول لمزودي البيانات (Providers)
    final fileProvider = Provider.of<FileProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;
    // تحديد ما إذا كان التطبيق يعمل على شاشة كبيرة (كمبيوتر/تابلت)
    final isDesktop = size.width > 900; 

    return Scaffold(
      body: Row(
        children: [
          // --- الجزء الأول: شريط التنقل الجانبي (Navigation Rail) ---
          // يظهر فقط في الشاشات الكبيرة (Desktop)
          if (isDesktop)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                // منطق التنقل بين الأقسام
                if (_selectedIndex == index && index == 0) {
                  // إذا ضغط المستخدم على "ملفاتي" وهو فيها أصلاً، نرجعه للمجلد الرئيسي
                  setState(() {
                    _pathSegments.clear();
                    _pathSegments.add('Home');
                    _currentPath = '/';
                  });
                  fileProvider.fetchFiles('/');
                }
                setState(() {
                  _selectedIndex = index;
                  _isSearching = false;
                  _searchController.clear();
                  fileProvider.setSearchQuery('');
                  fileProvider.clearFilters();
                  _clearSelection();
                });
                // جلب البيانات المناسبة للقسم المختار
                if (index == 0) {
                  fileProvider.fetchFiles(_currentPath);
                } else if (index == 1) {
                  fileProvider.fetchRecent();
                } else if (index == 2) {
                  fileProvider.fetchStarred();
                } else if (index == 3) {
                  fileProvider.fetchTrash();
                }
              },
              labelType: NavigationRailLabelType.none,
              backgroundColor: Theme.of(context).colorScheme.surface,
              elevation: 1,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Icon(Icons.cloud_done_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder_rounded),
                  label: Text('ملفاتي'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.access_time_outlined),
                  selectedIcon: Icon(Icons.access_time_filled_rounded),
                  label: Text('الأخيرة'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.star_outline_rounded),
                  selectedIcon: Icon(Icons.star_rounded),
                  label: Text('المميزة'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.delete_outline_rounded),
                  selectedIcon: Icon(Icons.delete_rounded),
                  label: Text('المحذوفات'),
                ),
              ],
              trailing: Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // زر تبديل الثيم (ليلي/نهاري)
                    IconButton(
                      icon: Icon(
                        Provider.of<ThemeProvider>(context).themeMode == ThemeMode.dark 
                          ? Icons.light_mode_rounded 
                          : Icons.dark_mode_rounded
                      ),
                      onPressed: () => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(
                        Provider.of<ThemeProvider>(context, listen: false).themeMode != ThemeMode.dark
                      ),
                    ),
                    const SizedBox(height: 8),
                    // زر تسجيل الخروج
                    IconButton(
                      icon: const Icon(Icons.logout_rounded),
                      onPressed: () => authProvider.signOut(),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            
          // --- الجزء الثاني: المحتوى الرئيسي (Main Content) ---
          Expanded(
            child: CustomScrollView(
              slivers: [
                // شريط التطبيق العلوي (AppBar)
                SliverAppBar(
                  floating: true,
                  pinned: true,
                  elevation: 0,
                  backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
                  title: _isMultiSelectMode
                      ? Text('${_selectedIds.length} عنصر مختار') // عرض عدد العناصر المختارة
                      : (_isSearching
                          ? Row(
                              children: [
                                // ويدجت البحث
                                Expanded(
                                  child: SearchBarWidget(
                                    controller: _searchController,
                                    onChanged: (value) => fileProvider.setSearchQuery(value),
                                    onClear: () => fileProvider.setSearchQuery(''),
                                  ),
                                ),
                                // زر الفلترة
                                IconButton(
                                  icon: const Icon(Icons.filter_list_rounded),
                                  onPressed: _showFilterSheet,
                                ),
                              ],
                            )
                          : Text(
                              // عرض اسم القسم أو المجلد الحالي كعنوان
                              _selectedIndex == 0 ? (_currentPath == '/' ? 'ملفاتي' : _pathSegments.last) : 
                              _selectedIndex == 1 ? 'الأخيرة' : 
                              _selectedIndex == 2 ? 'المميزة' : 'المحذوفات',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )),
                  actions: [
                    // أزرار التحكم (تتغير بناءً على وضع الاختيار)
                    if (_isMultiSelectMode) ...[
                      // أزرار العمليات الجماعية
                      IconButton(
                        icon: const Icon(Icons.star_rounded),
                        onPressed: () {
                          context.read<FileProvider>().toggleStarMultipleItems(_selectedIds.toList(), true);
                          _clearSelection();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.drive_file_move_rounded),
                        onPressed: () => _showBulkMoveDialog(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_rounded),
                        onPressed: () => _showBulkDeleteDialog(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clearSelection,
                      ),
                    ] else ...[
                      // الأزرار العادية
                      IconButton(
                        icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
                        onPressed: () {
                          setState(() {
                            _isSearching = !_isSearching;
                            if (!_isSearching) {
                              _searchController.clear();
                              fileProvider.setSearchQuery('');
                            }
                          });
                        },
                      ),
                      // زر إفراغ سلة المحذوفات (يظهر فقط في قسم المحذوفات)
                      if (_selectedIndex == 3 && fileProvider.items.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                          tooltip: 'إفراغ السلة',
                          onPressed: _showEmptyTrashDialog,
                        ),
                      // زر تبديل نمط العرض (شبكة/قائمة)
                      IconButton(
                        icon: Icon(_isGridView ? Icons.list_rounded : Icons.grid_view_rounded),
                        onPressed: () => setState(() => _isGridView = !_isGridView),
                      ),
                      // قائمة الترتيب
                      PopupMenuButton<SortBy>(
                        icon: const Icon(Icons.sort_rounded),
                        onSelected: (value) => fileProvider.setSort(value, fileProvider.sortAscending),
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: SortBy.name, child: Text('ترتيب حسب الاسم')),
                          const PopupMenuItem(value: SortBy.date, child: Text('ترتيب حسب التاريخ')),
                          const PopupMenuItem(value: SortBy.size, child: Text('ترتيب حسب الحجم')),
                        ],
                      ),
                      // زر إحصائيات التخزين
                      IconButton(
                        icon: const Icon(Icons.pie_chart_rounded),
                        onPressed: _showStorageAnalytics,
                      ),
                      // زر تسجيل الخروج (يظهر في الهواتف فقط في الـ AppBar)
                      if (!isDesktop)
                        IconButton(
                          icon: const Icon(Icons.logout_rounded),
                          onPressed: () => authProvider.signOut(),
                        ),
                    ],
                    const SizedBox(width: 8),
                  ],
                ),
                
                // شريط تقدم الرفع (يظهر عند رفع ملف جديد)
                if (fileProvider.isLoading && fileProvider.uploadProgress > 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('جاري الرفع...', style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('${(fileProvider.uploadProgress * 100).toInt()}%'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: fileProvider.uploadProgress,
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                // شريط المسار (Breadcrumbs): يسهل التنقل بين المجلدات المتداخلة
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: BreadcrumbBar(
                      pathSegments: _pathSegments,
                      onBreadcrumbTap: _onBreadcrumbTap,
                    ),
                  ),
                ),
                
                // قسم "الوصول السريع" (Quick Access): يعرض آخر الملفات والمجلدات
                if (_currentPath == '/' && _selectedIndex == 0 && fileProvider.items.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Text('الوصول السريع', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: fileProvider.items.take(5).length,
                        itemBuilder: (context, index) {
                          final item = fileProvider.items[index];
                          final isSelected = _selectedIds.contains(item.id);
                          return Container(
                            width: 160,
                            margin: const EdgeInsets.only(right: 16),
                            child: item is FolderItem 
                              ? FolderCard(
                                  folder: item, 
                                  isSelected: isSelected,
                                  onTap: () => _onFolderTap(item),
                                  onLongPress: () => _toggleSelection(item.id),
                                  onDelete: () => _showDeleteDialog(item),
                                  onRename: () => _showRenameDialog(item),
                                  onMove: () => _showMoveDialog(item),
                                  onDetails: () => _showDetailsSheet(item),
                                  onCustomize: () => _showCustomizeDialog(item),
                                  onToggleStar: () => fileProvider.toggleStar(item.id, !item.isStarred),
                                )
                              : FileCard(
                                  file: item as FileItem, 
                                  isSelected: isSelected,
                                  onTap: () => _onFileTap(item),
                                  onLongPress: () => _toggleSelection(item.id),
                                  onDelete: () => _showDeleteDialog(item),
                                  onRename: () => _showRenameDialog(item),
                                  onMove: () => _showMoveDialog(item),
                                  onDetails: () => _showDetailsSheet(item),
                                  onToggleStar: () => fileProvider.toggleStar(item.id, !item.isStarred),
                                ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: const SizedBox(height: 32)),
                ],
                
                // عنوان قسم "جميع الملفات"
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: Text('جميع الملفات', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                
                // عرض المحتوى بناءً على الحالة (تحميل، فارغ، أو قائمة ملفات)
                if (fileProvider.isLoading && fileProvider.uploadProgress == 0)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (fileProvider.items.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open_rounded,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'لا توجد عناصر هنا حالياً',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                // عرض العناصر بنمط الشبكة (Grid View)
                else if (_isGridView)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        // تحديد عدد الأعمدة تلقائياً حسب عرض الشاشة
                        crossAxisCount: size.width > 1400 ? 6 : (size.width > 1000 ? 4 : (size.width > 600 ? 3 : 2)),
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 1.0,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = fileProvider.items[index];
                          final isSelected = _selectedIds.contains(item.id);
                          if (item is FolderItem) {
                            return FolderCard(
                              folder: item,
                              isSelected: isSelected,
                              onTap: () => _onFolderTap(item),
                              onLongPress: () => _toggleSelection(item.id),
                              onDelete: () => _showDeleteDialog(item),
                              onRename: () => _showRenameDialog(item),
                              onMove: () => _showMoveDialog(item),
                              onDetails: () => _showDetailsSheet(item),
                              onCustomize: () => _showCustomizeDialog(item),
                              onShare: () => fileProvider.shareItem(item.id),
                              onToggleStar: () => fileProvider.toggleStar(item.id, !item.isStarred),
                            );
                          } else if (item is FileItem) {
                            return FileCard(
                              file: item,
                              isSelected: isSelected,
                              onTap: () => _onFileTap(item),
                              onLongPress: () => _toggleSelection(item.id),
                              onDelete: () => _showDeleteDialog(item),
                              onRename: () => _showRenameDialog(item),
                              onMove: () => _showMoveDialog(item),
                              onDetails: () => _showDetailsSheet(item),
                              onShare: () => fileProvider.shareItem(item.id),
                              onToggleStar: () => fileProvider.toggleStar(item.id, !item.isStarred),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        childCount: fileProvider.items.length,
                      ),
                    ),
                  )
                // عرض العناصر بنمط القائمة (List View)
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = fileProvider.items[index];
                          final isSelected = _selectedIds.contains(item.id);
                          return FileListTile(
                            item: item,
                            isSelected: isSelected,
                            onTap: () => item is FolderItem ? _onFolderTap(item) : _onFileTap(item as FileItem),
                            onLongPress: () => _toggleSelection(item.id),
                            onDelete: () => _showDeleteDialog(item),
                            onRename: () => _showRenameDialog(item),
                            onMove: () => _showMoveDialog(item),
                            onDetails: () => _showDetailsSheet(item),
                            onCustomize: item is FolderItem ? () => _showCustomizeDialog(item as FolderItem) : null,
                            onShare: () => fileProvider.shareItem(item.id),
                            onToggleStar: () => fileProvider.toggleStar(item.id, !item.isStarred),
                          );
                        },
                        childCount: fileProvider.items.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      // زر الإضافة العائم (FAB): يظهر فقط في قسم "ملفاتي"
      floatingActionButton: _selectedIndex == 0 && !_isMultiSelectMode ? FloatingActionButton.extended(
        onPressed: _showAddOptions,
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة جديد'),
        elevation: 4,
      ) : null,
      
      // شريط التنقل السفلي (Bottom Navigation): يظهر في الهواتف فقط
      bottomNavigationBar: !isDesktop ? BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          // نفس منطق التنقل الموجود في الشريط الجانبي
          if (_selectedIndex == index && index == 0) {
            setState(() {
              _pathSegments.clear();
              _pathSegments.add('Home');
              _currentPath = '/';
            });
            fileProvider.fetchFiles('/');
          }
          setState(() {
            _selectedIndex = index;
            _isSearching = false;
            _searchController.clear();
            fileProvider.setSearchQuery('');
            fileProvider.clearFilters();
            _clearSelection();
          });
          if (index == 0) {
            fileProvider.fetchFiles(_currentPath);
          } else if (index == 1) {
            fileProvider.fetchRecent();
          } else if (index == 2) {
            fileProvider.fetchStarred();
          } else if (index == 3) {
            fileProvider.fetchTrash();
          }
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.folder_outlined), activeIcon: Icon(Icons.folder_rounded), label: 'ملفاتي'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time_outlined), activeIcon: Icon(Icons.access_time_filled_rounded), label: 'الأخيرة'),
          BottomNavigationBarItem(icon: Icon(Icons.star_outline_rounded), activeIcon: Icon(Icons.star_rounded), label: 'المميزة'),
          BottomNavigationBarItem(icon: Icon(Icons.delete_outline_rounded), activeIcon: Icon(Icons.delete_rounded), label: 'المحذوفات'),
        ],
      ) : null,
    );
  }

  // دالة تبديل الاختيار (_toggleSelection):
  // تستخدم لتحديد عنصر واحد أو عدة عناصر عند الضغط المطول
  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isMultiSelectMode = false;
      } else {
        _selectedIds.add(id);
        _isMultiSelectMode = true;
      }
    });
  }

  // دالة إلغاء التحديد (_clearSelection)
  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _isMultiSelectMode = false;
    });
  }

  // دالة عرض الفلاتر (_showFilterSheet)
  void _showFilterSheet() {
    final fileProvider = context.read<FileProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _FilterSheet(
        onApply: (type, dateRange, sizeRange) {
          fileProvider.setFilters(type: type, dateRange: dateRange, sizeRange: sizeRange);
        },
        onClear: () {
          fileProvider.clearFilters();
        },
      ),
    );
  }

  // دالة حذف عدة عناصر (_showBulkDeleteDialog)
  void _showBulkDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف العناصر المختارة'),
        content: Text('هل أنت متأكد من نقل ${_selectedIds.length} عناصر إلى سلة المحذوفات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<FileProvider>().deleteMultipleItems(_selectedIds.toList());
              _clearSelection();
              Navigator.pop(context);
            },
            child: const Text('نقل للسلة', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // دالة نقل عدة عناصر (_showBulkMoveDialog):
  // تفتح نافذة لاختيار المجلد الوجهة لنقل العناصر المختارة إليه دفعة واحدة
  void _showBulkMoveDialog() {
    showDialog(
      context: context,
      builder: (context) => _FolderPicker(
        onFolderSelected: (targetPath) {
          // استدعاء دالة النقل الجماعي من Provider
          context.read<FileProvider>().moveMultipleItems(_selectedIds.toList(), targetPath);
          _clearSelection();
          Navigator.pop(context);
        },
      ),
    );
  }

  // دالة حذف عنصر واحد (_showDeleteDialog):
  // تتعامل مع الحذف العادي (نقل للسلة) أو الحذف النهائي (إذا كان العنصر في السلة أصلاً)
  void _showDeleteDialog(FileSystemEntity item) {
    final isTrash = _selectedIndex == 3; // هل نحن حالياً في قسم المحذوفات؟
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isTrash ? 'حذف نهائي' : 'نقل إلى سلة المحذوفات'),
        content: Text(isTrash 
          ? 'هل أنت متأكد من حذف "${item.name}" نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'
          : 'هل أنت متأكد من نقل "${item.name}" إلى سلة المحذوفات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          // إذا كان في السلة، نظهر زر الاستعادة
          if (isTrash)
            TextButton(
              onPressed: () {
                context.read<FileProvider>().restoreFromTrash(item.id);
                Navigator.pop(context);
              },
              child: const Text('استعادة'),
            ),
          // زر التأكيد (حذف نهائي أو نقل للسلة)
          TextButton(
            onPressed: () {
              if (isTrash) {
                context.read<FileProvider>().deletePermanently(item.id);
              } else {
                context.read<FileProvider>().moveToTrash(item.id);
              }
              Navigator.pop(context);
            },
            child: Text(isTrash ? 'حذف نهائي' : 'نقل للسلة', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // دالة إفراغ سلة المحذوفات (_showEmptyTrashDialog):
  void _showEmptyTrashDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إفراغ سلة المحذوفات'),
        content: const Text('هل أنت متأكد من حذف جميع العناصر في السلة نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<FileProvider>().emptyTrash();
              Navigator.pop(context);
            },
            child: const Text('إفراغ السلة', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // دالة إعادة التسمية (_showRenameDialog):
  void _showRenameDialog(FileSystemEntity item) {
    final controller = TextEditingController(text: item.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تسمية'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'الاسم الجديد',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != item.name) {
                context.read<FileProvider>().renameItem(item, newName);
              }
              Navigator.pop(context);
            },
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  // دالة نقل عنصر واحد (_showMoveDialog):
  void _showMoveDialog(FileSystemEntity item) {
    showDialog(
      context: context,
      builder: (context) => _FolderPicker(
        onFolderSelected: (targetPath) {
          if (targetPath != item.parentPath) {
            context.read<FileProvider>().moveItem(item, targetPath);
          }
          Navigator.pop(context);
        },
        currentItemPath: item is FolderItem ? item.path : null,
      ),
    );
  }

  // دالة عرض التفاصيل (_showDetailsSheet):
  // تظهر معلومات تقنية عن الملف أو المجلد في قائمة سفلية
  void _showDetailsSheet(FileSystemEntity item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  item is FolderItem ? Icons.folder_rounded : Icons.insert_drive_file_rounded,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailRow('النوع', item is FolderItem ? 'مجلد' : 'ملف'),
            _buildDetailRow('المسار', item.path),
            if (item is FileItem) _buildDetailRow('الحجم', _formatSize(item.size)),
            _buildDetailRow('تاريخ الإنشاء', DateFormat('yyyy-MM-dd HH:mm').format(item.createdAt)),
            _buildDetailRow('آخر تعديل', DateFormat('yyyy-MM-dd HH:mm').format(item.modifiedAt)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // دالة تخصيص المجلد (_showCustomizeDialog):
  // تسمح للمستخدم بتغيير لون المجلد أو اختيار إيموجي لتمييزه
  void _showCustomizeDialog(FolderItem folder) {
    Color pickerColor = folder.color != null ? Color(folder.color!) : Colors.blue;
    final emojiController = TextEditingController(text: folder.emoji);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تخصيص المجلد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emojiController,
                decoration: const InputDecoration(
                  labelText: 'رمز تعبيري (Emoji)',
                  hintText: 'مثلاً: 📁, 🚀, 🎨',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              const Text('لون المجلد', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // ويدجت اختيار اللون من مكتبة خارجية
              ColorPicker(
                pickerColor: pickerColor,
                onColorChanged: (color) => pickerColor = color,
                pickerAreaHeightPercent: 0.5,
                enableAlpha: false,
                labelTypes: const [],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<FileProvider>().updateFolderCustomization(
                folder.id,
                color: pickerColor.toARGB32(),
                emoji: emojiController.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text('حفظ التغييرات'),
          ),
        ],
      ),
    );
  }

  // دالة معاينة النصوص (_showTextPreview):
  // تقرأ محتوى الملفات النصية (Base64) وتعرضها للمستخدم
  void _showTextPreview(FileItem file) {
    String content = '';
    try {
      if (file.url.startsWith('data:')) {
        final base64Data = file.url.split(',').last;
        content = utf8.decode(base64Decode(base64Data));
      }
    } catch (e) {
      content = 'خطأ في قراءة محتوى الملف: $e';
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(file.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    content,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة إحصائيات التخزين (_showStorageAnalytics):
  // تعرض رسم بياني وتوزيع للمساحة المستخدمة حسب أنواع الملفات
  void _showStorageAnalytics() {
    final fileProvider = context.read<FileProvider>();
    final stats = fileProvider.getStorageStats();
    final total = stats['Total'] ?? 1.0;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تحليل مساحة التخزين', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Text('إجمالي الاستخدام: ${_formatSize(total.toInt())}', style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            // رسم بياني شريطي بسيط
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: [
                    if (stats['Images']! > 0)
                      Expanded(flex: (stats['Images']! / total * 100).toInt().clamp(1, 100), child: Container(color: Colors.blue)),
                    if (stats['Documents']! > 0)
                      Expanded(flex: (stats['Documents']! / total * 100).toInt().clamp(1, 100), child: Container(color: Colors.orange)),
                    if (stats['Others']! > 0)
                      Expanded(flex: (stats['Others']! / total * 100).toInt().clamp(1, 100), child: Container(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildStorageRow('الصور', stats['Images']!, Colors.blue, total),
            _buildStorageRow('المستندات', stats['Documents']!, Colors.orange, total),
            _buildStorageRow('أخرى', stats['Others']!, Colors.grey, total),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // مساعد لبناء سطر الإحصائيات
  Widget _buildStorageRow(String label, double size, Color color, double total) {
    final percentage = total > 0 ? (size / total * 100).toStringAsFixed(1) : '0.0';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text('${_formatSize(size.toInt())} ($percentage%)', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  // مساعد لبناء سطر التفاصيل
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // دالة تحويل الحجم (_formatSize):
  // تحول الرقم الخام (Bytes) إلى نص مفهوم (كيلوبايت، ميجابايت، إلخ)
  String _formatSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (bytes > 0) ? (math.log(bytes) / math.log(1024)).floor() : 0;
    return ((bytes / math.pow(1024, i)).toStringAsFixed(1)) + ' ' + suffixes[i];
  }
}

// --- ويدجت واجهة الفلاتر (_FilterSheet) ---
// شاشة منبثقة تسمح للمستخدم بتصفية الملفات حسب النوع والتاريخ والحجم
class _FilterSheet extends StatefulWidget {
  final Function(String?, DateTimeRange?, RangeValues?) onApply;
  final VoidCallback onClear;

  const _FilterSheet({required this.onApply, required this.onClear});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _selectedType;
  DateTimeRange? _selectedDateRange;
  RangeValues _selectedSizeRange = const RangeValues(0, 10240); // من 0 إلى 10 ميجابايت

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تصفية النتائج', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text('نوع الملف', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildTypeChip('الكل', null),
              _buildTypeChip('صور', 'image'),
              _buildTypeChip('مستندات', 'document'),
              _buildTypeChip('مجلدات', 'folder'),
            ],
          ),
          const SizedBox(height: 24),
          const Text('الفترة الزمنية', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              // فتح منتقي التاريخ من Flutter
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (range != null) setState(() => _selectedDateRange = range);
            },
            icon: const Icon(Icons.calendar_today_rounded, size: 18),
            label: Text(_selectedDateRange == null 
              ? 'اختر الفترة' 
              : '${DateFormat('MMM dd').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd').format(_selectedDateRange!.end)}'),
          ),
          const SizedBox(height: 24),
          const Text('الحجم (كيلوبايت)', style: const TextStyle(fontWeight: FontWeight.bold)),
          // منزلق لاختيار مدى الحجم
          RangeSlider(
            values: _selectedSizeRange,
            min: 0,
            max: 10240,
            divisions: 20,
            labels: RangeLabels(
              '${_selectedSizeRange.start.toInt()} KB',
              '${_selectedSizeRange.end.toInt()} KB',
            ),
            onChanged: (values) => setState(() => _selectedSizeRange = values),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    widget.onClear();
                    Navigator.pop(context);
                  },
                  child: const Text('مسح الكل'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(_selectedType, _selectedDateRange, _selectedSizeRange);
                    Navigator.pop(context);
                  },
                  child: const Text('تطبيق الفلاتر'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String? type) {
    final isSelected = _selectedType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedType = type);
      },
    );
  }
}

// --- ويدجت اختيار المجلد (_FolderPicker) ---
// نافذة تسمح للمستخدم بالتنقل داخل المجلدات لاختيار "مكان النقل"
class _FolderPicker extends StatefulWidget {
  final Function(String) onFolderSelected;
  final String? currentItemPath; // لمنع نقل المجلد داخل نفسه

  const _FolderPicker({required this.onFolderSelected, this.currentItemPath});

  @override
  State<_FolderPicker> createState() => _FolderPickerState();
}

class _FolderPickerState extends State<_FolderPicker> {
  String _currentPath = '/';
  final List<String> _pathSegments = ['Home'];

  @override
  Widget build(BuildContext context) {
    final fileProvider = Provider.of<FileProvider>(context);
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 400,
        height: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('نقل إلى...', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // شريط مسار مصغر داخل النافذة
            BreadcrumbBar(
              pathSegments: _pathSegments,
              onBreadcrumbTap: (index) {
                setState(() {
                  _pathSegments.removeRange(index + 1, _pathSegments.length);
                  _currentPath = index == 0 ? '/' : '/${_pathSegments.sublist(1).join('/')}';
                });
              },
            ),
            const Divider(height: 32),
            Expanded(
              child: StreamBuilder<List<FileSystemEntity>>(
                stream: fileProvider.getFilesStream(_currentPath),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  
                  // تصفية النتائج لعرض المجلدات فقط، واستثناء المجلد الحالي الذي يتم نقله
                  final folders = snapshot.data!.whereType<FolderItem>().where((f) => f.path != widget.currentItemPath).toList();
                  
                  if (folders.isEmpty) {
                    return const Center(child: Text('لا توجد مجلدات هنا'));
                  }
                  
                  return ListView.builder(
                    itemCount: folders.length,
                    itemBuilder: (context, index) {
                      final folder = folders[index];
                      return ListTile(
                        leading: const Icon(Icons.folder_rounded, color: Colors.blue),
                        title: Text(folder.name),
                        onTap: () {
                          setState(() {
                            _pathSegments.add(folder.name);
                            _currentPath = folder.path;
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => widget.onFolderSelected(_currentPath),
                  child: const Text('نقل هنا'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
