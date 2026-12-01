class SupabaseConfig {
  // Replace these with your Supabase project credentials from https://supabase.com
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';

  static bool get isConfigured =>
      url.startsWith('https://') &&
      !url.contains('YOUR_SUPABASE_URL') &&
      anonKey.isNotEmpty &&
      !anonKey.contains('YOUR_SUPABASE_ANON_KEY');
}
