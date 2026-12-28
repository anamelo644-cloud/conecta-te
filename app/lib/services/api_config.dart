// lib/services/api_config.dart

import 'auth_service.dart';

/// Configuração central da API
class ApiConfig {
  // Endereço da API. Para testar em local, usar o IP do computador na rede.
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2/conecta-te/api',
  );

  // Endpoints disponíveis
  static const String login = '$baseUrl/login.php';
  static const String register = '$baseUrl/register.php';
  static const String getPerfil = '$baseUrl/get_perfil.php';
  static const String updatePerfil = '$baseUrl/update_perfil.php';
  static const String submitParticipacao = '$baseUrl/submit_participacao.php';
  static const String getMinhasParticipacoes = '$baseUrl/get_minhas_participacoes.php';

  // Voluntariados
  static const String getVoluntariados = '$baseUrl/get_voluntariados.php';

  // Projetos
  static const String getProjetos = '$baseUrl/get_projetos.php';

  // Eventos
  static const String getEventos = '$baseUrl/get_eventos.php';
  static const String addParticipacao = '$baseUrl/add_participacao.php';
  static const String getUserParticipacoes = '$baseUrl/get_user_participacoes.php';

  // Recompensas (Sistema de Pontos)
  static const String getRecompensas = '$baseUrl/get_recompensas.php';
  static const String resgatarRecompensa = '$baseUrl/resgatar_recompensa.php';
  static const String getResgates = '$baseUrl/get_resgates.php';

  // Change Password (utilizador autenticado)
  static const String changePassword = '$baseUrl/change_password.php';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Headers padrão
  static Map<String, String> get headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  // Headers com autenticação
  static Map<String, String> get authHeaders {
    final token = AuthService().authToken;
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Eliminar conta
  static const String deleteAccount = '$baseUrl/delete_account.php';

  // Instituições
  static const String institutionLogin = '$baseUrl/instituicoes_login.php';
  static const String institutionRegister = '$baseUrl/instituicoes_register.php';
  static const String institutionCreateVoluntariado = '$baseUrl/instituicoes_create_voluntariado.php';
  static const String institutionCreateEvento = '$baseUrl/instituicoes_create_evento.php';
  static const String institutionCreateProjeto = '$baseUrl/instituicoes_create_projeto.php';
  static const String institutionGetConteudos = '$baseUrl/instituicoes_get_meus_conteudos.php';
  static const String institutionUpdateConteudo = '$baseUrl/instituicoes_update_conteudo.php';
  static const String institutionDeleteConteudo = '$baseUrl/instituicoes_delete_conteudo.php';
  static const String institutionSaveFcmToken = '$baseUrl/save_institution_fcm_token.php';
  static const String institutionCreateDonativo = '$baseUrl/instituicoes_create_donativo.php';
  static const String institutionUpdatePerfil = '$baseUrl/instituicoes_update_perfil.php';
  static const String institutionChangePassword = '$baseUrl/instituicoes_change_password.php';
  static const String institutionDeleteAccount = '$baseUrl/instituicoes_delete_account.php';
  static const String notifyInstitutionParticipation = '$baseUrl/notify_institution_participation.php';
  static const String institutionGetParticipacoes = '$baseUrl/instituicoes_get_participacoes.php';
  static const String institutionValidarParticipacao = '$baseUrl/instituicoes_validar_participacao.php';

  // Sugestões
  static const String criarSugestao = '$baseUrl/sugestoes_create.php';

  // Reportes
  static const String criarReporte = '$baseUrl/reportes_create.php';

  // Verificação de email
  static const String cancelRegistration = '$baseUrl/cancel_registration.php';
  static const String sendEmailVerification = '$baseUrl/send_email_verification.php';
  static const String verifyEmail = '$baseUrl/verify_email.php';
  static const String checkEmailVerified = '$baseUrl/check_email_verified.php';
}