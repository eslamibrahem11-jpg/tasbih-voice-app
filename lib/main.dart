import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/l10n/app_strings.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/ui/auth_screen.dart';
import 'ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
  ));
  await NotificationService.init();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }

  runApp(const ProviderScope(child: TasbihVoiceApp()));
}

class TasbihVoiceApp extends ConsumerWidget {
  const TasbihVoiceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preset = ref.watch(themeControllerProvider);
    final lang = ref.watch(languageProvider);
    return MaterialApp(
      title: 'زاد',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(preset),
      locale: lang.locale,
      supportedLocales: AppLanguage.values.map((l) => l.locale).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _skippedAsGuest = false;

  @override
  Widget build(BuildContext context) {
    final isSignedIn = SupabaseConfig.isConfigured &&
        Supabase.instance.client.auth.currentUser != null;

    if (isSignedIn || _skippedAsGuest || !SupabaseConfig.isConfigured) {
      return const HomeShell();
    }

    return AuthScreen(
      onSuccess: () => setState(() {}),
      onSkipGuest: () => setState(() => _skippedAsGuest = true),
    );
  }
}
