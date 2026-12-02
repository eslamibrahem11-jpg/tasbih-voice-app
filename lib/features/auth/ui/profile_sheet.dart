import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../scoreboard/data/scoreboard_repo.dart';
import '../logic/auth_service.dart';
import 'auth_screen.dart';

class ProfileSheet extends ConsumerStatefulWidget {
  const ProfileSheet({super.key});

  @override
  ConsumerState<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<ProfileSheet> {
  Future<UserProfile?>? _profileFuture;
  Future<List<FriendRequestItem>>? _requestsFuture;
  bool? _anonOverride;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _profileFuture = ref.read(authServiceProvider).getCurrentProfile();
      _requestsFuture =
          ref.read(scoreboardRepoProvider).fetchIncomingRequests();
    });
  }

  Future<void> _respond(int requestId, bool accept) async {
    final msg = await ref
        .read(scoreboardRepoProvider)
        .respondToRequest(requestId: requestId, accept: accept);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authServiceProvider);
    final isAnon = ref.watch(anonymousModeProvider);
    final lang = ref.watch(languageProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: SingleChildScrollView(
        child: FutureBuilder<UserProfile?>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = snapshot.data;
            if (profile == null) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'حسابك الشخصي',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'سجّل دخولك لحفظ تسبيحك واستقبال طلبات الصداقة ومنافسة أصدقائك.',
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.emeraldPrimary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                      );
                      if (ok == true) _reload();
                    },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('تسجيل الدخول / إنشاء حساب'),
                  ),
                ],
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor:
                          AppTheme.emeraldPrimary.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppTheme.emeraldPrimary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.displayName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (profile.email != null)
                            Text(
                              profile.email!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          if (isAnon)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.visibility_off_rounded,
                                    size: 14,
                                    color: Theme.of(context).colorScheme.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    S.tr(lang, 'anon_active'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Invite Code Box
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.goldAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.tr(lang, 'invite_code'),
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            profile.inviteCode,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.goldAccent,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'نسخ الرمز',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: profile.inviteCode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ رمز الدعوة')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Incoming Friend Requests Section
                FutureBuilder<List<FriendRequestItem>>(
                  future: _requestsFuture,
                  builder: (context, reqSnap) {
                    final reqs = reqSnap.data ?? [];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${S.tr(lang, 'friend_requests')} (${reqs.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.emeraldPrimary,
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              onPressed: _reload,
                            ),
                          ],
                        ),
                        if (reqs.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              'لا توجد طلبات صداقة معلّقة حالياً.',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          )
                        else
                          ...reqs.map((req) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.person_add_rounded,
                                    color: AppTheme.goldAccent,
                                  ),
                                  title: Text(
                                    req.senderName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: const Text('يريد إضافتك كصديق'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'قبول',
                                        icon: const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppTheme.emeraldPrimary,
                                        ),
                                        onPressed: () =>
                                            _respond(req.requestId, true),
                                      ),
                                      IconButton(
                                        tooltip: 'رفض',
                                        icon: const Icon(
                                          Icons.cancel_rounded,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () =>
                                            _respond(req.requestId, false),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(S.tr(lang, 'anon_mode')),
                  subtitle: const Text('يظهر اسمك بصيغة "مُسبّح خفي" لدى الآخرين'),
                  value: isAnon,
                  onChanged: (val) async {
                    final err = await ref
                        .read(anonymousModeProvider.notifier)
                        .toggle(val);
                    if (!context.mounted) return;
                    if (err != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                    } else {
                      ref.read(scoreboardRefreshProvider.notifier).state++;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(val
                              ? 'تم تفعيل الوضع الخفي في الترتيب'
                              : 'تم إظهار اسمك في الترتيب'),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await auth.signOut();
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(S.tr(lang, 'sign_out')),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (dCtx) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: AlertDialog(
                          title: const Text('حذف الحساب نهائياً'),
                          content: const Text(
                            'هل أنت متأكد؟ سيتم حذف حسابك وسجل التسبيح نهائياً ولا يمكن التراجع.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dCtx, false),
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(dCtx, true),
                              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                              child: const Text('حذف نهائي'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await Supabase.instance.client.rpc('delete_own_account');
                      } catch (_) {}
                      await auth.signOut();
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: const Text('حذف الحساب نهائياً'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
