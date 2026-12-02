import '../../auth/logic/auth_service.dart';
import '../../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/ui/profile_sheet.dart';
import '../../tasbih/logic/tasbih_controller.dart';
import '../data/scoreboard_repo.dart';

class ScoreboardScreen extends ConsumerStatefulWidget {
  const ScoreboardScreen({super.key});

  @override
  ConsumerState<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends ConsumerState<ScoreboardScreen> {
  LeaderboardPeriod _period = LeaderboardPeriod.daily;
  bool _friendsOnly = true;

  void _showAddFriendDialog() {
    final codeController = TextEditingController();
    bool loading = false;
    String? feedback;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة صديق برمز الدعوة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  hintText: 'أدخل رمز الدعوة (مثال: TSB-4821)',
                  border: OutlineInputBorder(),
                ),
              ),
              if (feedback != null) ...[
                const SizedBox(height: 12),
                Text(
                  feedback!,
                  style: const TextStyle(fontSize: 13, color: Colors.amber),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(ctx),
              child: const Text('إغلاق'),
            ),
            FilledButton(
              onPressed: loading
                  ? null
                  : () async {
                      setDialogState(() {
                        loading = true;
                        feedback = null;
                      });
                      final msg = await ref
                          .read(scoreboardRepoProvider)
                          .addFriendByCode(codeController.text);
                      if (!ctx.mounted) return;
                      if (msg.contains('بنجاح')) {
                        Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(msg)));
                          setState(() {});
                        }
                      } else {
                        setDialogState(() {
                          loading = false;
                          feedback = msg;
                        });
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(scoreboardRepoProvider);
    final lang = ref.watch(languageProvider);
    final isAnon = ref.watch(anonymousModeProvider);
    ref.watch(scoreboardRefreshProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.tr(lang, 'leaderboard_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'تحديث الترتيب',
                      onPressed: () => setState(() {}),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    IconButton(
                      tooltip: 'حسابي',
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const ProfileSheet(),
                      ).then((_) => setState(() {})),
                      icon: Icon(isAnon ? Icons.visibility_off_rounded : Icons.account_circle_rounded, size: 26, color: isAnon ? AppTheme.goldAccent : null),
                    ),
                    const SizedBox(width: 4),
                    FilledButton.tonalIcon(
                      onPressed: _showAddFriendDialog,
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(S.tr(lang, 'add_friend')),
                    ),
                  ],
                ),
              ],
            ),
            if (!SupabaseConfig.isConfigured) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.goldAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'الوضع التجريبي مفعل حالياً — أضف مفاتيح Supabase للمزامنة المباشرة.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Period selector (Daily / Weekly / Monthly)
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<LeaderboardPeriod>(
                segments: [
                  ButtonSegment(
                      value: LeaderboardPeriod.daily, label: Text(S.tr(lang, 'period_daily'))),
                  ButtonSegment(
                      value: LeaderboardPeriod.weekly, label: Text(S.tr(lang, 'period_weekly'))),
                  ButtonSegment(
                      value: LeaderboardPeriod.monthly, label: Text(S.tr(lang, 'period_monthly'))),
                ],
                selected: {_period},
                onSelectionChanged: (set) =>
                    setState(() => _period = set.first),
              ),
            ),
            const SizedBox(height: 10),

            // Friends vs Global clean toggle
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.group_rounded, size: 18),
                    label: Text(S.tr(lang, 'friends_only')),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.public_rounded, size: 18),
                    label: Text(S.tr(lang, 'global_all')),
                  ),
                ],
                selected: {_friendsOnly},
                onSelectionChanged: (s) =>
                    setState(() => _friendsOnly = s.first),
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<LeaderboardEntry>>(
                future: repo.fetchLeaderboard(
                  period: _period,
                  friendsOnly: _friendsOnly,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'تعذر تحميل الترتيب — اضغط زر التحديث فوق.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }
                  final entries = snapshot.data ?? [];
                  if (entries.isEmpty) {
                    return const Center(
                      child: Text('لا يوجد متصدرون بعد — ابدأ التسبيح الآن!'),
                    );
                  }
                  return ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final rank = index + 1;
                      final medalColor = switch (rank) {
                        1 => AppTheme.goldAccent,
                        2 => const Color(0xFFC0C0C0),
                        3 => const Color(0xFFCD7F32),
                        _ => Colors.grey,
                      };

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: entry.isCurrentUser
                            ? AppTheme.emeraldPrimary.withValues(alpha: 0.16)
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: medalColor.withValues(alpha: 0.2),
                            foregroundColor: medalColor,
                            child: Text(
                              '#$rank',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            entry.displayName,
                            style: TextStyle(
                              fontWeight: entry.isCurrentUser
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${entry.totalCount} تسبيحة',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.emeraldPrimary,
                                ),
                              ),
                              if (!_friendsOnly && !entry.isCurrentUser) ...[
                                const SizedBox(width: 6),
                                IconButton(
                                  tooltip: 'إضافة كصديق',
                                  icon: const Icon(
                                    Icons.person_add_rounded,
                                    color: AppTheme.goldAccent,
                                    size: 20,
                                  ),
                                  onPressed: () async {
                                    final msg =
                                        await repo.addFriendById(entry.userId);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                              SnackBar(content: Text(msg)));
                                      setState(() {});
                                    }
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
