class SupabaseConfig {
  static const String url = 'https://rxwjrablagvnjvzhowhm.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ4d2pyYWJsYWd2bmp2emhvd2htIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTYxNTM4ODksImV4cCI6MjExMTcyOTg4OX0.YAQAMyy7jvOb6xojNQ0o3-kSnVhovH3W1siAdOFhTHw';

  static bool get isConfigured =>
      url.startsWith('https://') && anonKey.isNotEmpty;
}
