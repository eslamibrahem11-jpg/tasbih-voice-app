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

class FriendRequestItem {
  final int requestId;
  final String senderId;
  final String senderName;

  const FriendRequestItem({
    required this.requestId,
    required this.senderId,
    required this.senderName,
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
    if (client.auth.currentUser == null) {
      return 'سجّل دخولك الأول عشان تبعت طلب صداقة.';
    }
    try {
      final res = await client.rpc(
        'send_friend_request',
        params: {'target_user_id': friendId},
      );
      return (res as String?) ?? 'تم إرسال طلب الصداقة!';
    } on PostgrestException catch (e) {
      return 'تعذر الإرسال: ${e.message}';
    } catch (e) {
      return 'حصل خطأ: $e';
    }
  }

  Future<String> addFriendByCode(String inviteCode) async {
    if (!SupabaseConfig.isConfigured) {
      return 'أضف مفاتيح Supabase الأول.';
    }
    final clean = inviteCode.trim().toUpperCase();
    if (clean.isEmpty) return 'اكتب كود الدعوة الأول.';
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      return 'سجّل دخولك الأول عشان تبعت طلب صداقة.';
    }
    try {
      final res = await client.rpc(
        'send_friend_request_by_code',
        params: {'code': clean},
      );
      return (res as String?) ?? 'تم إرسال طلب الصداقة!';
    } on PostgrestException catch (e) {
      return 'تعذر الإرسال: ${e.message}';
    } catch (e) {
      return 'حصل خطأ: $e';
    }
  }

  Future<List<FriendRequestItem>> fetchIncomingRequests() async {
    if (!SupabaseConfig.isConfigured) return [];
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return [];
    try {
      final rows =
          await client.rpc('get_incoming_friend_requests') as List<dynamic>;
      return rows.map((row) {
        final m = row as Map<String, dynamic>;
        return FriendRequestItem(
          requestId: (m['request_id'] as num).toInt(),
          senderId: m['sender_id'] as String,
          senderName: (m['sender_name'] as String?) ?? 'مستخدم',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<String> respondToRequest({
    required int requestId,
    required bool accept,
  }) async {
    if (!SupabaseConfig.isConfigured) return '';
    try {
      final res = await Supabase.instance.client.rpc(
        'respond_friend_request',
        params: {'req_id': requestId, 'accept': accept},
      );
      return (res as String?) ?? (accept ? 'تم القبول!' : 'تم الرفض.');
    } catch (e) {
      return 'حصل خطأ: $e';
    }
  }
}

final scoreboardRepoProvider = Provider<ScoreboardRepository>((ref) {
  return ScoreboardRepository();
});
