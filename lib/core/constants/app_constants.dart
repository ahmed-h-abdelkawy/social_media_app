abstract final class AppConstants {
  static const String appName = 'Social Media App';
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLEKEY',
  );
}
