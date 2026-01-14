import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

// شاشة تسجيل الدخول (LoginScreen): الواجهة الأولى التي يراها المستخدم للدخول إلى حسابه
// تم تصميم هذه الشاشة باستخدام Material 3 مع دعم كامل للوضع الداكن والتدرجات اللونية
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // تعريف متحكمات حقول النص (Text Editing Controllers)
  // تُستخدم للوصول إلى النصوص التي يكتبها المستخدم داخل الحقول
  final _emailController = TextEditingController(); // متحكم حقل البريد الإلكتروني
  final _passwordController = TextEditingController(); // متحكم حقل كلمة المرور
  
  // متغير حالة (State Variable) لتحديد ما إذا كانت هناك عملية تسجيل دخول جارية حالياً
  // يُستخدم لإظهار مؤشر التحميل (Loading Indicator) ومنع النقر المتكرر
  bool _isLoading = false;

  // دالة تنفيذ عملية تسجيل الدخول (_login):
  // تقوم بالاتصال بـ AuthProvider لإرسال البيانات إلى Firebase
  void _login() async {
    // تفعيل حالة التحميل لتحديث الواجهة
    setState(() => _isLoading = true);
    
    // استدعاء دالة تسجيل الدخول من مزود الخدمة (Provider)
    // نقوم باستخدام .trim() لإزالة أي مسافات زائدة قد يكتبها المستخدم بالخطأ
    final error = await context.read<AuthProvider>().signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        
    // إيقاف حالة التحميل بعد انتهاء المحاولة (سواء نجحت أو فشلت)
    setState(() => _isLoading = false);

    // التحقق من وجود خطأ: إذا كانت قيمة error ليست null، فهذا يعني فشل العملية
    if (error != null && mounted) {
      // عرض رسالة الخطأ للمستخدم في شريط تنبيه سفلي (SnackBar)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: Theme.of(context).colorScheme.error, // تلوين التنبيه باللون الأحمر
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // استخدام Container لتغطية كامل الشاشة وإضافة خلفية متدرجة
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          // إضافة تدرج لوني ناعم (Gradient) ليعطي مظهراً احترافياً
          gradient: LinearGradient(
            begin: Alignment.topLeft, // يبدأ التدرج من أعلى اليسار
            end: Alignment.bottomRight, // ينتهي في أسفل اليمين
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.05), // لون خفيف جداً من اللون الأساسي
              Theme.of(context).colorScheme.surface, // لون السطح الافتراضي
            ],
          ),
        ),
        child: Center(
          // استخدام SingleChildScrollView لضمان عدم اختفاء العناصر عند ظهور لوحة المفاتيح
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              // تحديد أقصى عرض للنموذج (400 بكسل) لضمان مظهره الجيد على الشاشات الكبيرة
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface, // لون خلفية النموذج
                borderRadius: BorderRadius.circular(24), // حواف دائرية كبيرة
                border: Border.all(
                  // إضافة حدود خفيفة جداً للنموذج
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
                // إضافة ظل (Shadow) ليعطي إيحاءً بالعمق (Elevation)
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // جعل العمود يأخذ أقل مساحة ممكنة
                crossAxisAlignment: CrossAxisAlignment.stretch, // جعل العناصر تمتد بكامل العرض
                children: [
                  // الجزء العلوي: أيقونة القفل
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  
                  // عنوان الترحيب الرئيسي
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  
                  // نص فرعي توضيحي
                  Text(
                    'Sign in to manage your files',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 32),
                  
                  // حقل إدخال البريد الإلكتروني (Email Field)
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress, // تحديد نوع لوحة المفاتيح للإيميل
                    decoration: InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: const Icon(Icons.email_outlined), // أيقونة داخل الحقل
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // حقل إدخال كلمة المرور (Password Field)
                  TextField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    obscureText: true, // إخفاء النص (النقاط) للأمان
                  ),
                  const SizedBox(height: 24),
                  
                  // زر تسجيل الدخول (Login Button):
                  // يظهر مؤشر تحميل إذا كانت العملية جارية، وإلا يظهر الزر العادي
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : FilledButton(
                          onPressed: _login, // استدعاء دالة تسجيل الدخول عند النقر
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('تسجيل الدخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                  const SizedBox(height: 16),
                  
                  // رابط الانتقال لشاشة التسجيل (Register Link)
                  TextButton(
                    onPressed: () {
                      // الانتقال إلى شاشة إنشاء حساب جديد
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: const Text('ليس لديك حساب؟ سجل الآن'),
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
