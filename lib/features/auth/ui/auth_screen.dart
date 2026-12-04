import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/auth_service.dart';

class AuthScreen extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;
  final VoidCallback? onSkipGuest;

  const AuthScreen({
    super.key,
    this.onSuccess,
    this.onSkipGuest,
  });

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLogin = false; // Default to Sign Up for new users
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = ref.read(authServiceProvider);
    final err = _isLogin
        ? await auth.signIn(email: _emailCtrl.text, password: _passCtrl.text)
        : await auth.signUp(
            email: _emailCtrl.text,
            password: _passCtrl.text,
            displayName: _nameCtrl.text,
          );

    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });

    if (err == null) {
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else {
        Navigator.of(context).pop(true);
      }
    }
  }

    Future<void> _showForgotPasswordDialog() async {
    final ctrl = TextEditingController(text: _emailCtrl.text.trim());
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة تعيين كلمة المرور'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('إرسال الرابط')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final email = ctrl.text.trim();
    if (!email.contains('@')) return;
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'https://eslamibrahem11-jpg.github.io/tasbih-voice-app/reset-password.html',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني ✉️')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر الإرسال: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preset = ref.watch(themeControllerProvider);
    final isGate = widget.onSuccess != null;

    return ThreeDBackground(
      preset: preset,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: isGate
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                title: Text(_isLogin ? 'تسجيل الدخول' : 'إنشاء حساب جديد'),
              ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.mosque_rounded,
                        size: 64,
                        color: preset.primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'وَتَزَوَّدُوا فَإِنَّ خَيْرَ الزَّادِ التَّقْوَىٰ',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: preset.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin
                            ? 'سجّل الدخول لحفظ تسبيحك ومنافسة أصدقائك'
                            : 'أنشئ حسابك في «زاد» لحفظ ذكرك اليومي والتنافس مع الأصدقاء',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'اسم المستخدم',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'أدخل اسمك (حرفين على الأقل)'
                              : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'أدخل بريداً إلكترونياً صحيحاً'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل'
                            : null,
                      ),
                      if (_isLogin) Align(alignment: AlignmentDirectional.centerEnd, child: TextButton(onPressed: _showForgotPasswordDialog, child: const Text('نسيت كلمة المرور؟'))),
                if (_error != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: preset.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  _isLogin ? 'تسجيل الدخول' : 'إنشاء الحساب',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => setState(() {
                          _isLogin = !_isLogin;
                          _error = null;
                        }),
                        child: Text(
                          _isLogin
                              ? 'ليس لديك حساب؟ أنشئ حساباً جديداً'
                              : 'لديك حساب بالفعل؟ سجّل الدخول',
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          if (widget.onSkipGuest != null) {
                            widget.onSkipGuest!();
                          } else {
                            Navigator.of(context).pop(false);
                          }
                        },
                        child: const Text(
                          'المتابعة كضيف لاحقاً',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
