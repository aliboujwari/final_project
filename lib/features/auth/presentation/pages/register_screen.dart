import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

// شاشة إنشاء حساب جديد (RegisterScreen): تتيح للمستخدمين الجدد الانضمام للتطبيق
// تم تصميمها لتكون متناسقة تماماً مع شاشة تسجيل الدخول من حيث الألوان والتنسيق
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // تعريف متحكمات حقول النص (Controllers) لجلب البيانات المدخلة
  final _emailController = TextEditingController(); // حقل البريد الإلكتروني
  final _passwordController = TextEditingController(); // حقل كلمة المرور
  
  // متغير لمتابعة حالة التحميل (Loading) لمنع المستخدم من ضغط الزر أكثر من مرة
  bool _isLoading = false;

  // دالة تنفيذ عملية التسجيل (_register):
  void _register() async {
    // إظهار مؤشر التحميل في الواجهة
    setState(() => _isLoading = true);
    
    // استدعاء دالة signUp من AuthProvider للتواصل مع Firebase
    final error = await context.read<AuthProvider>().signUp(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        
    // إخفاء مؤشر التحميل بعد انتهاء المحاولة
    setState(() => _isLoading = false);

    // معالجة النتيجة:
    if (error != null && mounted) {
      // في حال وجود خطأ (مثلاً الإيميل مستخدم مسبقاً)، نعرض رسالة تنبيه
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
      ));
    } else if (mounted) {
      // في حال النجاح، نغلق هذه الشاشة ونعود لشاشة تسجيل الدخول
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // استخدام Container لإضافة الخلفية المتدرجة لكامل الشاشة
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              // تحديد عرض النموذج ليكون متناسقاً على جميع الشاشات
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
                // إضافة ظل ناعم للبطاقة
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // أيقونة إضافة مستخدم جديد في أعلى البطاقة
                  Icon(
                    Icons.person_add_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  
                  // عنوان الشاشة الرئيسي
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  
                  // نص تشجيعي للمستخدم
                  Text(
                    'Join us to start managing your files',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 32),
                  
                  // حقل إدخال البريد الإلكتروني الجديد
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // حقل إدخال كلمة المرور الجديدة
                  TextField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    obscureText: true, // إخفاء النص للأمان
                  ),
                  const SizedBox(height: 24),
                  
                  // زر تنفيذ عملية التسجيل أو مؤشر التحميل
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : FilledButton(
                          onPressed: _register,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('إنشاء الحساب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                  const SizedBox(height: 16),
                  
                  // رابط للعودة لشاشة تسجيل الدخول إذا كان لدى المستخدم حساب بالفعل
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('لديك حساب بالفعل؟ سجل دخولك'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
