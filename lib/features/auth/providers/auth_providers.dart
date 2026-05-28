import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Single point of access to the configured Supabase client. Wrapping it in a
/// provider keeps tests and dev tools free to substitute a fake later.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Streams every auth event from the SDK (signed in, signed out, token refresh,
/// initial session restore on cold start). Anything that needs to react to
/// session changes watches this — the AuthGate is the main consumer.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

/// Current session, with a cache-first fallback so the very first frame after
/// cold start doesn't flash "no session" while the stream is still wiring up.
final currentSessionProvider = Provider<Session?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final stream = ref.watch(authStateProvider);
  return stream.when(
    data: (state) => state.session,
    loading: () => client.auth.currentSession,
    error: (_, _) => null,
  );
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(currentSessionProvider)?.user;
});

/// True once the signed-in user has a `profiles` row. Used by the gate to decide
/// between Onboarding (no row) and HomeShell (row present). Re-runs whenever
/// the user changes (sign-in, sign-out, account switch).
final profileExistsProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return false;
  final row = await ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .select('user_id')
      .eq('user_id', user.id)
      .maybeSingle();
  return row != null;
});
