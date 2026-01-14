import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// مزود خدمة المصادقة (Auth Provider) - المسؤول عن إدارة حالة تسجيل دخول المستخدم
class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance; // مرجع لخدمة Firebase Auth
  User? _user; // كائن المستخدم الحالي

  User? get user => _user; // الحصول على بيانات المستخدم
  bool get isAuthenticated => _user != null; // التأكد من أن المستخدم مسجل الدخول

  AuthProvider() {
    // مراقبة التغييرات في حالة المصادقة (تسجيل دخول/خروج) بشكل تلقائي
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners(); // تحديث الواجهات عند تغيير الحالة
    });
  }

  // دالة إنشاء حساب جديد باستخدام البريد الإلكتروني وكلمة المرور
  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null; // نجاح العملية
    } on FirebaseAuthException catch (e) {
      return e.message; // إرجاع رسالة الخطأ في حال الفشل
    }
  }

  // دالة تسجيل الدخول
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // دالة تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
