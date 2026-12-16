/// Configuração do backend.
///
/// As chaves NÃO ficam no código. Passe na hora de rodar:
///   flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ...
///
/// Sem as chaves, o app abre em MODO DEMONSTRAÇÃO, com dados de exemplo
/// rotulados, para navegar e testar as telas sem travar.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isDemo => !hasBackend;
}
