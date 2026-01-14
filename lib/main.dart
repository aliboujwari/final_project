import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/file_manager/presentation/providers/file_provider.dart';
import 'features/file_manager/presentation/pages/home_screen.dart';
import 'features/auth/presentation/pages/login_screen.dart';

// نقطة انطلاق التطبيق - الدالة الرئيسية
void main() async {
  // التأكد من تهيئة أدوات Flutter قبل البدء
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // تهيئة Firebase - قاعدة البيانات السحابية
    if (kIsWeb) {
      // إعدادات خاصة بمتصفح الويب
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyClqOA8CZxqvm30rmOEs9sWyZGKGgSyK5Y",
          authDomain: "aliboujwari.firebaseapp.com",
          projectId: "aliboujwari",
          storageBucket: "aliboujwari.firebasestorage.app",
          messagingSenderId: "960300275060",
          appId: "1:960300275060:web:d1d34ddeb3726b21b40821",
          measurementId: "G-JQWM9Y7N03",
        ),
      );
    } else {
      // إعدادات خاصة بالهاتف (أندرويد و iOS)
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(
    // استخدام MultiProvider لإدارة حالة التطبيق في جميع الشاشات
    MultiProvider(
      providers: [
        // مزود خدمة المصادقة (تسجيل الدخول)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // مزود خدمة إدارة الملفات (الرفع، الحذف، العرض)
        ChangeNotifierProvider(create: (_) => FileProvider()),
        // مزود خدمة الثيم (الوضع الليلي والعادي)
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// الكلاس الرئيسي للتطبيق
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // الوصول إلى مزودي الحالة (Providers)
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return MaterialApp(
      title: 'File Manager',
      debugShowCheckedModeBanner: false,
      // إعدادات الثيم (الألوان والخطوط)
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      // تحديد الشاشة الرئيسية بناءً على حالة تسجيل الدخول
      home: authProvider.isAuthenticated ? const HomeScreen() : const LoginScreen(),
    );
  }
}


