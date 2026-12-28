// lib/utils/constants.dart

import '../services/api_config.dart'; // ⬅️ ADICIONADO

/// Constantes globais da aplicação Conecta-te
/// Centraliza configurações, URLs e valores fixos

class AppConstants {
  // ============================================
  // URLS DA API
  // ============================================

  /// URL base da API - AGORA usa ApiConfig.baseUrl que muda automaticamente
  /// ⬇️ CORRIGIDO: Usa ApiConfig em vez de IP fixo
  static String get apiBaseUrl => ApiConfig.baseUrl;

  // Endpoints principais - AGORA usam getter dinâmico
  static String get loginEndpoint => '${ApiConfig.baseUrl}/login.php';
  static String get registerEndpoint => '${ApiConfig.baseUrl}/register.php';
  static String get eventosEndpoint => '${ApiConfig.baseUrl}/get_eventos.php';
  static String get voluntariadosEndpoint => '${ApiConfig.baseUrl}/get_voluntariados.php';
  static String get projetosEndpoint => '${ApiConfig.baseUrl}/get_projetos.php';
  static String get recompensasEndpoint => '${ApiConfig.baseUrl}/get_recompensas.php';

  // ============================================
  // URLS LEGAIS (HOSPEDAR ANTES DE USAR)
  // ============================================

  /// URL da Política de Privacidade
  /// ⚠️ SUBSTITUIR após hospedar em GitHub Pages/Netlify
  static const String privacyPolicyUrl =
      'https://anamelo644-cloud.github.io/conectate-legal/politica_privacidade.html';

  /// URL dos Termos e Condições
  /// ⚠️ SUBSTITUIR após hospedar em GitHub Pages/Netlify
  static const String termsConditionsUrl =
      'https://anamelo644-cloud.github.io/conectate-legal/';

  // ============================================
  // CORES DA APLICAÇÃO
  // ============================================

  /// Verde principal do Conecta-te
  static const int primaryGreen = 0xFF6CB245;

  /// Verde claro (fundos)
  static const int lightGreen = 0xFFE8F3E8;

  /// Verde escuro (texto)
  static const int darkGreen = 0xFF2C3E2E;

  /// Cinzento para textos secundários
  static const int textGrey = 0xFF6B7A6B;

  // ============================================
  // IDADES (RGPD)
  // ============================================

  /// Idade mínima absoluta para usar a app
  static const int minimumAge = 13;

  /// Idade mínima recomendada (sem autorização parental)
  static const int recommendedAge = 16;

  // ============================================
  // TIPOS DE UTILIZADOR
  // ============================================

  static const String tipoBeneficiario = 'beneficiario';
  static const String tipoAjudante = 'ajudante';
  static const String tipoHibrido = 'hibrido';
  static const String tipoAdmin = 'admin';

  static const List<String> tiposUtilizador = [
    tipoBeneficiario,
    tipoAjudante,
    tipoHibrido,
  ];

  // ============================================
  // PONTOS E RECOMPENSAS
  // ============================================

  /// Pontos ganhos por participação em evento
  static const int pontosPorEvento = 10;

  /// Pontos ganhos por voluntariado
  static const int pontosPorVoluntariado = 20;

  // ============================================
  // VALIDAÇÕES
  // ============================================

  /// Comprimento mínimo da password
  static const int minPasswordLength = 6;

  /// Comprimento máximo do nome
  static const int maxNameLength = 100;

  // ============================================
  // STORAGE KEYS (SharedPreferences)
  // ============================================

  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyUserTipo = 'user_tipo';
  static const String keyUserPontos = 'user_pontos';
  static const String keyAuthToken = 'auth_token';
  static const String keyIsFirstLogin = 'is_first_login';
  static const String keyPushNotificationsEnabled = 'push_notifications';
  static const String keyAnalyticsEnabled = 'analytics_enabled';
  static const String keyEmailPromotionsEnabled = 'email_promotions';

  // ============================================
  // MENSAGENS DE ERRO PADRÃO
  // ============================================

  static const String errorNetwork = 'Erro de conexão. Verifique a internet.';
  static const String errorServer = 'Erro no servidor. Tente novamente.';
  static const String errorUnknown = 'Erro desconhecido. Contacte o suporte.';
  static const String errorInvalidCredentials = 'Email ou palavra-passe incorretos.';
  static const String errorEmailExists = 'Este email já está registado.';

  // ============================================
  // CONTACTOS
  // ============================================

  static const String supportEmail = 'conectate.suporte.pt@gmail.com';
  static const String supportEmailSubject = 'Conecta-te - Suporte';

  // ============================================
  // MÉTODOS AUXILIARES
  // ============================================

  /// Obter nome amigável do tipo de utilizador
  static String getTipoUtilizadorNome(String tipo) {
    switch (tipo) {
      case tipoBeneficiario:
        return 'Beneficiário';
      case tipoAjudante:
        return 'Ajudante';
      case tipoHibrido:
        return 'Híbrido';
      case tipoAdmin:
        return 'Administrador';
      default:
        return 'Desconhecido';
    }
  }

  /// Obter descrição do tipo de utilizador
  static String getTipoUtilizadorDescricao(String tipo) {
    switch (tipo) {
      case tipoBeneficiario:
        return 'Recebe apoio da comunidade';
      case tipoAjudante:
        return 'Oferece apoio através de eventos e voluntariados';
      case tipoHibrido:
        return 'Recebe e oferece apoio';
      default:
        return '';
    }
  }
}

/// Extensão para facilitar acesso às cores
extension AppColorsExtension on int {
  /// Converte int para Color do Flutter
  /// Uso: AppConstants.primaryGreen.toColor()
  static int toColor(int colorValue) => colorValue;
}