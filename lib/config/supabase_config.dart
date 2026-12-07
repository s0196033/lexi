
class SupabaseConfig {
  static const String projectUrl =
      'https://iduxsoxgqiqkslfiucuj.supabase.co';

  static const String publishableKey =
      'sb_publishable_OrxS8r5n8OqbJUnsp0zPaA_pfryxQDV';

  static const String functionName = 'dictionary-lookup';

  static String get dictionaryFunctionUrl =>
  '$projectUrl/functions/v1/$functionName';
}
