class SupabaseConfig {
  static const String url = 'https://rxwjrablagvnjvzhowhm.supabase.co';
  static const String anonKey = 'sb_publishable_NlwgvHLl0pvPkA4RD7iFyA_ADyVELJ3';

  static bool get isConfigured =>
      url.startsWith('https://') && anonKey.isNotEmpty;
}
