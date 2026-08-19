import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/widgets/auth_gate.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  runApp(const ProviderScope(child: FreshStartApp()));
}

/// Convenience accessor for the configured client. Prefer the
/// `supabaseClientProvider` inside widgets/providers; this is for non-widget
/// call sites that don't have a `ref`.
final supabase = Supabase.instance.client;

class FreshStartApp extends StatelessWidget {
  const FreshStartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fresh Start',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // English everywhere, on every device: `locale` pins the app regardless
      // of the device language, so a Spanish or French phone still renders
      // English. Strings live in ARB so a second language is a file away, but
      // no other locale ships today.
      locale: const Locale('en'),
      supportedLocales: const [Locale('en')],
      home: const AuthGate(),
    );
  }
}
