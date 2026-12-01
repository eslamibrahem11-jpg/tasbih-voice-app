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

    final row = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (row == null) {
      final fallbackName = (user.userMetadata?['display_name'] as String?) ??
          user.email?.split('@').first ??
          'مستخدم';
      final inserted = await client
          .from('profiles')
          .upsert({'id': user.id, 'display_name': fallbackName})
          .select()
          .single();
      return UserProfile(
        id: user.id,
        displayName: inserted['display_name'] as String,
        inviteCode: inserted['invite_code'] as String,
        isAnonymous: inserted['is_anonymous'] as bool? ?? false,
        email: user.email,
      );
    }

    return UserProfile(
      id: user.id,
      displayName: row['display_name'] as String,
      inviteCode: row['invite_code'] as String,
      isAnonymous: row['is_anonymous'] as bool? ?? false,
      email: user.email,
    );
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      return 'أضف مفاتيح Supabase في supabase_config.dart الأول لتفعيل الحسابات.';
    }
    try {
      final client = Supabase.instance.client;
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim()},
      );
      if (res.user != null) {
        await client.from('profiles').upsert({
          'id': res.user!.id,
          'display_name': displayName.trim(),
        });
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'حصل خطأ أثناء إنشاء الحساب: $e';
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      return 'أضف مفاتيح Supabase في supabase_config.dart الأول لتفعيل الحسابات.';
    }
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'حصل خطأ أثناء تسجيل الدخول: $e';
    }
  }

  Future<void> setAnonymousMode(bool isAnonymous) async {
    if (!SupabaseConfig.isConfigured) return;
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    await client
        .from('profiles')
        .update({'is_anonymous': isAnonymous})
        .eq('id', user.id);
  }

  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
