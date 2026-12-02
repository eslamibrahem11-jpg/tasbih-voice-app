import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

class UserProfile {
  final String id;
  final String displayName;
  final String inviteCode;
  final bool isAnonymous;
  final String? email;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.inviteCode,
    required this.isAnonymous,
    this.email,
  });
}

class AuthService {
  bool get isSignedIn =>
      SupabaseConfig.isConfigured &&
      Supabase.instance.client.auth.currentUser != null;

  Future<UserProfile?> getCurrentProfile() async {
    if (!SupabaseConfig.isConfigured) {
      return const UserProfile(
        id: 'guest',
        displayName: 'ضيف (الوضع التجريبي)',
        inviteCode: 'TSB-DEMO01',
        isAnonymous: false,
      );
    }

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return null;

    final fallbackName = (user.userMetadata?['display_name'] as String?) ??
        user.email?.split('@').first ??
        'مستخدم';
    final fallbackCode = 'TSB-${user.id.substring(0, 6).toUpperCase()}';

    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (row != null) {
        return UserProfile(
          id: user.id,
          displayName: (row['display_name'] as String?) ?? fallbackName,
          inviteCode: (row['invite_code'] as String?) ?? fallbackCode,
          isAnonymous: row['is_anonymous'] as bool? ?? false,
          email: user.email,
        );
      }

      final inserted = await client
          .from('profiles')
          .upsert({'id': user.id, 'display_name': fallbackName})
          .select()
          .single();
      return UserProfile(
        id: user.id,
        displayName: (inserted['display_name'] as String?) ?? fallbackName,
        inviteCode: (inserted['invite_code'] as String?) ?? fallbackCode,
        isAnonymous: inserted['is_anonymous'] as bool? ?? false,
        email: user.email,
      );
    } catch (_) {
      // Never treat an already authenticated user as logged out
      return UserProfile(
        id: user.id,
        displayName: fallbackName,
        inviteCode: fallbackCode,
        isAnonymous: false,
        email: user.email,
      );
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      return 'يرجى إعداد مفاتيح Supabase أولاً لتفعيل الحسابات.';
    }
    try {
      final client = Supabase.instance.client;
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim()},
      );
      if (res.session == null) {
        // Try signing in directly in case the account already existed
        final loginRes = await client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
        if (loginRes.session == null) {
          return 'تم إنشاء الحساب لكن لم تفتح الجلسة — جرّب تسجيل الدخول مباشرة.';
        }
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'حدث خطأ أثناء إنشاء الحساب: $e';
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      return 'يرجى إعداد مفاتيح Supabase أولاً لتفعيل الحسابات.';
    }
    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (res.session == null) {
        return 'لم يتم تسجيل الدخول — تأكد من البريد وكلمة المرور.';
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'حدث خطأ أثناء تسجيل الدخول: $e';
    }
  }

  Future<String?> setAnonymousMode(bool isAnonymous) async {
    if (!SupabaseConfig.isConfigured) return 'Supabase غير مُعدّ.';
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return 'يرجى تسجيل الدخول أولاً.';
    try {
      await client.rpc(
        'set_anonymous_mode',
        params: {'p_anonymous': isAnonymous},
      );
      return null;
    } catch (e) {
      return 'تعذر تحديث الوضع الخفي: $e';
    }
  }

  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());


class AnonymousModeNotifier extends StateNotifier<bool> {
  final AuthService _auth;

  AnonymousModeNotifier(this._auth) : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final local = prefs.getBool('is_anonymous_mode') ?? false;
    state = local;
    final profile = await _auth.getCurrentProfile();
    if (profile != null) {
      state = profile.isAnonymous;
      await prefs.setBool('is_anonymous_mode', profile.isAnonymous);
    }
  }

  Future<String?> toggle(bool value) async {
    final prev = state;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_anonymous_mode', value);
    final err = await _auth.setAnonymousMode(value);
    if (err != null) {
      state = prev;
      await prefs.setBool('is_anonymous_mode', prev);
      return err;
    }
    return null;
  }
}

final anonymousModeProvider =
    StateNotifierProvider<AnonymousModeNotifier, bool>((ref) {
  return AnonymousModeNotifier(ref.watch(authServiceProvider));
});
