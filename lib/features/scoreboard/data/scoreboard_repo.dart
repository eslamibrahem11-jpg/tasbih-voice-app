import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

enum LeaderboardPeriod { daily, weekly, monthly }

class LeaderboardEntry {
  final String userId;
  final String displayName;
  final int totalCount;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.totalCount,
    this.isCurrentUser = false,
  });
}

class ScoreboardRepository {
  int _localSessionTotal = 0;
  final List<LeaderboardEntry> _demoFriends = [
    const LeaderboardEntry(userId: 'f1', displayName: 'أحمد طارق', totalCount: 640),
    const LeaderboardEntry(userId: 'f2', displayName: 'عمر محمود', totalCount: 510),
    const LeaderboardEntry(userId: 'f3', displayName: 'يوسف خالد', totalCount: 330),
  ];

  Future<void> recordTasbih({required String dhikrId, required int delta}) async {
    _localSessionTotal += delta;
    if (!SupabaseConfig.isConfigured) return;

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;

    try {
      await client.from('tasbih_logs').insert({
        'user_id': user.id,
        'dhikr_id': dhikrId,
        'count': delta,
      });
    } catch (_) {
      try {
        final name = (user.userMetadata?['display_name'] as String?) ??
            user.email?.split('@').first ??
            'مستخدم';
        await client.from('profiles').upsert({
          'id': user.id,
          'display_name': name,
        });
        await client.from('tasbih_logs').insert({
          'user_id': user.id,
          'dhikr_id': dhikrId,
          'count': delta,
        });
      } catch (_) {}
    }
  }

  Future<List<LeaderboardEntry>> fetchLeaderboard({
    required LeaderboardPeriod period,
    required bool friendsOnly,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      final multiplier = switch (period) {
        LeaderboardPeriod.daily => 1,
        LeaderboardPeriod.weekly => 6,
        LeaderboardPeriod.monthly => 24,
      };
      final list = [
        ..._demoFriends.map((e) => LeaderboardEntry(
              userId: e.userId,
              displayName: e.displayName,
              totalCount: e.totalCount * multiplier,
            )),
        LeaderboardEntry(
          userId: 'me',
          displayName: 'أنت',
          totalCount: _localSessionTotal,
          isCurrentUser: true,
        ),
      ];
      list.sort((a, b) => b.totalCount.compareTo(a.totalCount));
      return list;
    }

    final client = Supabase.instance.client;
    final currentUserId = client.auth.currentUser?.id;
    final rpcName = switch (period) {
      LeaderboardPeriod.daily => 'get_daily_leaderboard',
      LeaderboardPeriod.weekly => 'get_weekly_leaderboard',
      LeaderboardPeriod.monthly => 'get_monthly_leaderboard',
    };

    final rows = await client.rpc(rpcName, params: {
      'only_friends': friendsOnly,
    }) as List<dynamic>;

    return rows.map((row) {
      final map = row as Map<String, dynamic>;
      return LeaderboardEntry(
        userId: map['user_id'] as String,
        displayName: (map['is_anonymous'] == true)
            ? 'مُسبّح خفي'
            : (map['display_name'] as String? ?? 'مستخدم'),
        totalCount: (map['total_count'] as num).toInt(),
        isCurrentUser: map['user_id'] == currentUserId,
      );
    }).toList();
  }


  Future<String> addFriendById(String friendId) async {
    if (!SupabaseConfig.isConfigured) {
      return 'أضف مفاتيح Supabase الأول.';
    }
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return 'سجّل دخولك الأول عشان تضيف أصحابك.';
    if (user.id == friendId) return 'ده حسابك إنت!';
    try {
      await client.from('friendships').upsert({
        'user_id': user.id,
        'friend_id': friendId,
      });
      return 'تمت إضافة صديقك بنجاح 🎉';
    } on PostgrestException catch (e) {
      return 'تعذرت الإضافة: ${e.message}';
    } catch (e) {
      return 'حصل خطأ: $e';
    }
  }

  Future<String> addFriendByCode(String inviteCode) async {
    if (!SupabaseConfig.isConfigured) {
      _demoFriends.add(LeaderboardEntry(
        userId: 'demo_${_demoFriends.length}',
        displayName: 'صديق ($inviteCode)',
        totalCount: 198,
      ));
      return 'تمت إضافة الصديق في الوضع التجريبي (اربط Supabase للتزامن الحقيقي)';
    }

    final clean = inviteCode.trim().toUpperCase();
    if (clean.isEmpty) {
      return 'اكتب كود الدعوة الأول.';
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      return 'سجّل دخولك الأول عشان تقدر تضيف أصحابك.';
    }
    try {
      await client.rpc('add_friend_by_code', params: {'code': clean});
      return 'تمت إضافة صديقك لقائمة التنافس بنجاح 🎉';
    } on PostgrestException catch (e) {
      if (e.message.contains('Invite code not found')) {
        return 'الكود ده مش موجود — تأكد إن صديقك عمل حساب وهات كوده الصح.';
      }
      if (e.message.contains('friendships_check')) {
        return 'ده كودك إنت! ابعته لصاحبك وخد الكود بتاعه.';
      }
      return 'تعذرت الإضافة: ${e.message}';
    } catch (e) {
      return 'حصل خطأ أثناء الإضافة: $e';
    }
  }
}

final scoreboardRepoProvider = Provider<ScoreboardRepository>((ref) {
  return ScoreboardRepository();
});
