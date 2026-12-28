<?php
/**
 * ========================================
 * CONECTA-TE API - Helper de Notificações
 * ========================================
 * Funções para enviar notificações push via Firebase Cloud Messaging (API V1)
 */

// ============================================
// CONFIGURAÇÃO FCM V1
// ============================================

// Chave privada do Firebase. NUNCA usar o ficheiro .json diretamente:
// qualquer pessoa o podia descarregar pelo browser.
// 1. Firebase Console > Project Settings > Service Accounts > Generate new private key
// 2. Mudar o nome do ficheiro para firebase-service-account.json.php
// 3. Acrescentar esta primeira linha, antes do JSON:
//    <?php exit; __halt_compiler();
define('FCM_SERVICE_ACCOUNT_FILE', __DIR__ . '/firebase-service-account.json.php');

// ID do projeto Firebase (encontras no ficheiro da chave, em "project_id")
define('FCM_PROJECT_ID', 'o-teu-projeto-firebase'); // Alterar para o teu project_id

// Cache do access token em memória (válido dentro do mesmo request PHP)
$fcmAccessToken = null;
$fcmTokenExpiry = 0;

// Ficheiro de cache persistente entre requests
define('FCM_TOKEN_CACHE_FILE', sys_get_temp_dir() . '/fcm_access_token.json');

/**
 * Obter Access Token para FCM API V1 usando Service Account
 * Usa cache em ficheiro para evitar um pedido HTTP à Google em cada request.
 *
 * @return string|null Access token ou null em caso de erro
 */
function getFCMAccessToken() {
    global $fcmAccessToken, $fcmTokenExpiry;

    // 1. Cache em memória (mesmo request)
    if ($fcmAccessToken && time() < ($fcmTokenExpiry - 300)) {
        return $fcmAccessToken;
    }

    // 2. Cache em ficheiro (entre requests)
    if (file_exists(FCM_TOKEN_CACHE_FILE)) {
        $cached = json_decode(file_get_contents(FCM_TOKEN_CACHE_FILE), true);
        if ($cached && isset($cached['token'], $cached['expiry']) && time() < ($cached['expiry'] - 300)) {
            $fcmAccessToken = $cached['token'];
            $fcmTokenExpiry = $cached['expiry'];
            return $fcmAccessToken;
        }
    }

    // Verificar se o ficheiro existe
    if (!file_exists(FCM_SERVICE_ACCOUNT_FILE)) {
        error_log("FCM: Ficheiro de service account não encontrado: " . FCM_SERVICE_ACCOUNT_FILE);
        return null;
    }

    // Ler service account
    // O JSON começa na primeira chaveta, depois da linha de proteção
    $conteudo = file_get_contents(FCM_SERVICE_ACCOUNT_FILE);
    if (strpos($conteudo, '<?php exit;') !== 0) {
        error_log("FCM: Falta a linha de proteção no ficheiro da chave");
        return null;
    }
    $serviceAccount = json_decode((string)strstr($conteudo, '{'), true);

    if (!$serviceAccount) {
        error_log("FCM: Erro ao ler service account JSON");
        return null;
    }

    // Criar JWT
    $now = time();
    $expiry = $now + 3600; // 1 hora

    $header = [
        'alg' => 'RS256',
        'typ' => 'JWT'
    ];

    $claims = [
        'iss' => $serviceAccount['client_email'],
        'sub' => $serviceAccount['client_email'],
        'aud' => 'https://oauth2.googleapis.com/token',
        'iat' => $now,
        'exp' => $expiry,
        'scope' => 'https://www.googleapis.com/auth/firebase.messaging'
    ];

    // Codificar header e claims
    $headerEncoded = base64UrlEncode(json_encode($header));
    $claimsEncoded = base64UrlEncode(json_encode($claims));

    // Assinar com chave privada
    $signatureInput = $headerEncoded . '.' . $claimsEncoded;
    $privateKey = openssl_pkey_get_private($serviceAccount['private_key']);

    if (!$privateKey) {
        error_log("FCM: Erro ao carregar chave privada");
        return null;
    }

    openssl_sign($signatureInput, $signature, $privateKey, OPENSSL_ALGO_SHA256);
    $signatureEncoded = base64UrlEncode($signature);

    $jwt = $signatureInput . '.' . $signatureEncoded;

    // Trocar JWT por access token
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, 'https://oauth2.googleapis.com/token');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
        'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion' => $jwt
    ]));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 30);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    if ($httpCode !== 200) {
        error_log("FCM: Erro ao obter access token - HTTP $httpCode: $response");
        return null;
    }

    $tokenData = json_decode($response, true);

    if (!isset($tokenData['access_token'])) {
        error_log("FCM: Access token não encontrado na resposta");
        return null;
    }

    // Guardar em cache (memória + ficheiro para persistência entre requests)
    $fcmAccessToken = $tokenData['access_token'];
    $fcmTokenExpiry = $now + ($tokenData['expires_in'] ?? 3600);

    @file_put_contents(FCM_TOKEN_CACHE_FILE, json_encode([
        'token'  => $fcmAccessToken,
        'expiry' => $fcmTokenExpiry,
    ]));

    return $fcmAccessToken;
}

/**
 * Base64 URL encode (sem padding)
 */
function base64UrlEncode($data) {
    return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
}

/**
 * Enviar notificação para um utilizador específico
 *
 * @param mysqli $conn Conexão à BD
 * @param int $userId ID do utilizador
 * @param string $title Título da notificação
 * @param string $body Corpo da notificação
 * @param array $data Dados adicionais (opcional)
 * @param string $tipo Tipo de notificação para tracking
 * @return bool Sucesso ou falha
 */
function sendNotificationToUser($conn, $userId, $title, $body, $data = [], $tipo = 'geral') {
    // Obter FCM token do utilizador
    $stmt = $conn->prepare("SELECT fcm_token FROM utilizadores WHERE id = ? AND fcm_token IS NOT NULL");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        $stmt->close();
        error_log("FCM: Utilizador $userId não tem token FCM registado — notificação não enviada");
        return false;
    }

    $user = $result->fetch_assoc();
    $stmt->close();

    $fcmToken = $user['fcm_token'];

    // Verificar configurações de notificação do utilizador
    if (!shouldSendNotification($conn, $userId, $tipo)) {
        return false; // Utilizador desativou este tipo de notificação
    }

    // Enviar notificação
    $success = sendFCMNotification($fcmToken, $title, $body, $data);

    // Registar no histórico
    saveNotificationHistory($conn, $userId, $tipo, $title, $body, $data);

    return $success;
}

/**
 * Enviar notificação para múltiplos utilizadores
 *
 * @param mysqli $conn Conexão à BD
 * @param array $userIds Array de IDs de utilizadores
 * @param string $title Título da notificação
 * @param string $body Corpo da notificação
 * @param array $data Dados adicionais (opcional)
 * @param string $tipo Tipo de notificação
 * @return int Número de notificações enviadas com sucesso
 */
function sendNotificationToUsers($conn, $userIds, $title, $body, $data = [], $tipo = 'geral') {
    $successCount = 0;

    foreach ($userIds as $userId) {
        if (sendNotificationToUser($conn, $userId, $title, $body, $data, $tipo)) {
            $successCount++;
        }
    }

    return $successCount;
}

/**
 * Enviar notificação para um tópico (todos os subscritos)
 *
 * @param string $topic Nome do tópico
 * @param string $title Título da notificação
 * @param string $body Corpo da notificação
 * @param array $data Dados adicionais (opcional)
 * @return bool Sucesso ou falha
 */
function sendNotificationToTopic($topic, $title, $body, $data = []) {
    $payload = [
        'message' => [
            'topic' => $topic,
            'data' => array_map('strval', array_merge($data, [
                'title' => $title,
                'body'  => $body,
            ])),
            'android' => [
                'priority' => 'high',
            ],
        ],
    ];

    return sendFCMRequest($payload);
}

/**
 * Enviar notificação FCM para um token específico
 *
 * @param string $token FCM token do dispositivo
 * @param string $title Título
 * @param string $body Corpo
 * @param array $data Dados adicionais
 * @return bool
 */
function sendFCMNotification($token, $title, $body, $data = []) {
    // Data-only message: o background handler Flutter mostra a notificação local
    // Isto garante que onBackgroundMessage() dispara sempre (mesmo em background/terminado)
    $payload = [
        'message' => [
            'token' => $token,
            'data' => array_map('strval', array_merge($data, [
                'title' => $title,
                'body'  => $body,
            ])),
            'android' => [
                'priority' => 'high',
            ],
        ],
    ];

    return sendFCMRequest($payload);
}

/**
 * Enviar request para FCM API V1
 *
 * @param array $payload Dados da notificação
 * @return bool
 */
function sendFCMRequest($payload) {
    $accessToken = getFCMAccessToken();

    if (!$accessToken) {
        error_log("FCM: Não foi possível obter access token");
        return false;
    }

    $url = 'https://fcm.googleapis.com/v1/projects/' . FCM_PROJECT_ID . '/messages:send';

    $headers = [
        'Authorization: Bearer ' . $accessToken,
        'Content-Type: application/json',
    ];

    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
    curl_setopt($ch, CURLOPT_TIMEOUT, 30);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $error = curl_error($ch);
    curl_close($ch);

    if ($error) {
        error_log("FCM cURL Error: " . $error);
        return false;
    }

    if ($httpCode !== 200) {
        error_log("FCM HTTP Error: " . $httpCode . " - " . $response);
        return false;
    }

    $result = json_decode($response, true);

    // Na API V1, sucesso retorna o "name" da mensagem
    if (isset($result['name'])) {
        return true;
    }

    error_log("FCM Error Response: " . $response);
    return false;
}

/**
 * Verificar se deve enviar notificação baseado nas preferências do utilizador
 *
 * @param mysqli $conn
 * @param int $userId
 * @param string $tipo
 * @return bool
 */
function shouldSendNotification($conn, $userId, $tipo) {
    // Verificar se tabela existe antes de consultar
    $tableCheck = $conn->query("SHOW TABLES LIKE 'notificacoes_config'");
    if (!$tableCheck || $tableCheck->num_rows === 0) {
        return true; // Tabela não existe = enviar tudo
    }

    $stmt = $conn->prepare("SELECT * FROM notificacoes_config WHERE id_utilizador = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        $stmt->close();
        return true; // Sem configuração = enviar tudo
    }

    $config = $result->fetch_assoc();
    $stmt->close();

    // Mapear tipo para coluna
    $tipoParaColuna = [
        'novo_evento' => 'novos_eventos',
        'novo_voluntariado' => 'novos_voluntariados',
        'novo_projeto' => 'novos_projetos',
        'novo_donativo' => 'novos_donativos',
        'participacao_aprovada' => 'participacao_validada',
        'participacao_rejeitada' => 'participacao_validada',
        'nova_recompensa' => 'novas_recompensas',
        'anuncio' => 'anuncios_gerais',
        'geral' => 'anuncios_gerais',
    ];

    $coluna = $tipoParaColuna[$tipo] ?? 'anuncios_gerais';

    return (bool)($config[$coluna] ?? true);
}

/**
 * Guardar notificação no histórico
 *
 * @param mysqli $conn
 * @param int $userId
 * @param string $tipo
 * @param string $titulo
 * @param string $mensagem
 * @param array $dadosExtra
 */
function saveNotificationHistory($conn, $userId, $tipo, $titulo, $mensagem, $dadosExtra = []) {
    $dadosJson = !empty($dadosExtra) ? json_encode($dadosExtra) : null;

    $stmt = $conn->prepare("INSERT INTO notificacoes_enviadas
                            (id_utilizador, tipo, titulo, mensagem, dados_extra)
                            VALUES (?, ?, ?, ?, ?)");
    $stmt->bind_param("issss", $userId, $tipo, $titulo, $mensagem, $dadosJson);
    $stmt->execute();
    $stmt->close();
}

/**
 * Obter notificações não lidas de um utilizador
 *
 * @param mysqli $conn
 * @param int $userId
 * @param int $limit
 * @return array
 */
function getUnreadNotifications($conn, $userId, $limit = 20) {
    $stmt = $conn->prepare("SELECT * FROM notificacoes_enviadas
                            WHERE id_utilizador = ? AND lida = 0
                            ORDER BY enviada_em DESC
                            LIMIT ?");
    $stmt->bind_param("ii", $userId, $limit);
    $stmt->execute();
    $result = $stmt->get_result();

    $notifications = [];
    while ($row = $result->fetch_assoc()) {
        $notifications[] = $row;
    }
    $stmt->close();

    return $notifications;
}

/**
 * Marcar notificação como lida
 *
 * @param mysqli $conn
 * @param int $notificationId
 * @param int $userId
 * @return bool
 */
function markNotificationAsRead($conn, $notificationId, $userId) {
    $stmt = $conn->prepare("UPDATE notificacoes_enviadas
                            SET lida = 1, lida_em = NOW()
                            WHERE id = ? AND id_utilizador = ?");
    $stmt->bind_param("ii", $notificationId, $userId);
    $success = $stmt->execute();
    $stmt->close();

    return $success;
}

// ============================================
// FUNÇÕES DE NOTIFICAÇÃO ESPECÍFICAS
// ============================================

/**
 * Notificar sobre novo evento
 */
function notifyNewEvento($conn, $eventoNome, $eventoId) {
    sendNotificationToTopic(
        'all_users',
        'Novo Evento!',
        "Foi adicionado um novo evento: $eventoNome",
        [
            'type' => 'novo_evento',
            'id' => $eventoId,
        ]
    );
}

/**
 * Notificar sobre novo voluntariado
 */
function notifyNewVoluntariado($conn, $voluntariadoNome, $voluntariadoId) {
    sendNotificationToTopic(
        'voluntariados',
        'Novo Voluntariado!',
        "Nova oportunidade: $voluntariadoNome",
        [
            'type' => 'novo_voluntariado',
            'id' => $voluntariadoId,
        ]
    );
}

/**
 * Notificar sobre novo projeto
 */
function notifyNewProjeto($conn, $projetoNome, $projetoId) {
    sendNotificationToTopic(
        'all_users',
        'Novo Projeto!',
        "Confere o novo projeto: $projetoNome",
        [
            'type' => 'novo_projeto',
            'id' => $projetoId,
        ]
    );
}

/**
 * Notificar sobre novo donativo
 */
function notifyNewDonativo($conn, $donativoNome, $donativoId) {
    sendNotificationToTopic(
        'donativos',
        'Novo Pedido de Donativo!',
        "Podes ajudar: $donativoNome",
        [
            'type' => 'novo_donativo',
            'id' => $donativoId,
        ]
    );
}

/**
 * Notificar utilizador sobre participação aprovada
 */
function notifyParticipacaoAprovada($conn, $userId, $atividadeNome, $pontosGanhos) {
    sendNotificationToUser(
        $conn,
        $userId,
        'Participação Aprovada!',
        "A tua participação em \"$atividadeNome\" foi aprovada. Ganhaste $pontosGanhos pontos!",
        [
            'type' => 'participacao_aprovada',
            'pontos' => $pontosGanhos,
        ],
        'participacao_aprovada'
    );
}

/**
 * Notificar utilizador sobre participação rejeitada
 */
function notifyParticipacaoRejeitada($conn, $userId, $atividadeNome, $motivo = null) {
    $body = "A tua participação em \"$atividadeNome\" foi rejeitada.";
    if ($motivo) {
        $body .= " Motivo: $motivo";
    }

    sendNotificationToUser(
        $conn,
        $userId,
        'Participação Rejeitada',
        $body,
        [
            'type' => 'participacao_rejeitada',
            'motivo' => $motivo,
        ],
        'participacao_rejeitada'
    );
}

/**
 * Notificar sobre nova recompensa disponível
 */
function notifyNewRecompensa($conn, $recompensaNome, $pontosNecessarios) {
    sendNotificationToTopic(
        'ajudantes',
        'Nova Recompensa!',
        "Nova recompensa disponivel: $recompensaNome ($pontosNecessarios pontos)",
        [
            'type' => 'nova_recompensa',
        ]
    );
}

/**
 * Lembrete semanal automático
 * Enviado no Domingo para Ajudantes e Híbridos
 * (Híbridos também subscrevem ao tópico 'ajudantes')
 */
function notifyWeeklyReminder() {
    sendNotificationToTopic(
        'ajudantes',
        'Lembrete Semanal',
        'Participaste em algo? Submete e ganha pontos!',
        ['type' => 'lembrete_semanal']
    );
}

// ============================================
// NOTIFICACOES PARA INSTITUICOES
// ============================================

/**
 * Enviar notificacao para uma instituicao
 */
function sendNotificationToInstituicao($conn, $instituicaoId, $title, $body, $data = []) {
    $stmt = $conn->prepare("SELECT fcm_token FROM instituicoes WHERE id = ? AND fcm_token IS NOT NULL");
    $stmt->bind_param("i", $instituicaoId);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        $stmt->close();
        error_log("[FCM] Instituição $instituicaoId sem token FCM");
        return false;
    }

    $row = $result->fetch_assoc();
    $stmt->close();

    return sendFCMNotification($row['fcm_token'], $title, $body, $data);
}

/**
 * Notificar instituicao que foi aprovada
 */
function notifyInstituicaoAprovada($conn, $instituicaoId, $nomeInstituicao) {
    return sendNotificationToInstituicao(
        $conn,
        $instituicaoId,
        'Conta Aprovada!',
        "A sua instituição \"$nomeInstituicao\" foi aprovada. Já pode aceder ao painel e criar conteúdos.",
        [
            'type' => 'instituicao_aprovada',
            'instituicao_id' => (string)$instituicaoId,
        ]
    );
}

/**
 * Notificar instituicao que foi rejeitada
 */
function notifyInstituicaoRejeitada($conn, $instituicaoId, $nomeInstituicao, $motivo) {
    return sendNotificationToInstituicao(
        $conn,
        $instituicaoId,
        'Registo Nao Aprovado',
        "A sua instituição \"$nomeInstituicao\" não foi aprovada. Motivo: $motivo",
        [
            'type' => 'instituicao_rejeitada',
            'instituicao_id' => (string)$instituicaoId,
            'motivo' => $motivo,
        ]
    );
}

/**
 * Notificar instituicao que o conteudo foi aprovado
 */
function notifyConteudoAprovado($conn, $instituicaoId, $nomeConteudo, $tipoConteudo) {
    return sendNotificationToInstituicao(
        $conn,
        $instituicaoId,
        'Conteúdo Aprovado!',
        "O seu $tipoConteudo \"$nomeConteudo\" foi aprovado e já está visível na app.",
        [
            'type' => 'conteudo_aprovado',
            'instituicao_id' => (string)$instituicaoId,
            'tipo_conteudo' => $tipoConteudo,
        ]
    );
}

/**
 * Notificar UTILIZADORES que um novo conteúdo de instituição foi aprovado (primeira aprovação)
 * Usa as funções notifyNew* existentes baseadas no tipo
 */
function notifyNovoConteudoUsers($conn, $nomeConteudo, $tipoConteudo, $conteudoId) {
    switch ($tipoConteudo) {
        case 'evento':
            notifyNewEvento($conn, $nomeConteudo, $conteudoId);
            break;
        case 'voluntariado':
            notifyNewVoluntariado($conn, $nomeConteudo, $conteudoId);
            break;
        case 'projeto':
            notifyNewProjeto($conn, $nomeConteudo, $conteudoId);
            break;
        case 'donativo':
            notifyNewDonativo($conn, $nomeConteudo, $conteudoId);
            break;
    }
}

/**
 * Notificar UTILIZADORES que um conteúdo aprovado foi atualizado (re-aprovação)
 * Envia para o tópico correto baseado no tipo
 */
function notifyConteudoAtualizadoUsers($tipoConteudo, $nomeConteudo, $conteudoId) {
    $tipoLabel = ucfirst($tipoConteudo);

    // Determinar tópico por tipo (igual às notificações de novo conteúdo)
    $topico = 'all_users';
    if ($tipoConteudo === 'voluntariado') $topico = 'voluntariados';
    if ($tipoConteudo === 'donativo')     $topico = 'donativos';

    sendNotificationToTopic(
        $topico,
        "$tipoLabel Atualizado",
        "\"$nomeConteudo\" foi atualizado. Confere as novidades!",
        [
            'type'         => 'conteudo_atualizado',
            'tipo_conteudo' => $tipoConteudo,
            'id'           => (string)$conteudoId,
        ]
    );
}

/**
 * Notificar utilizador que o reporte foi resolvido
 */
function notifyReporteResolvido($conn, $userId, $notasAdmin = null) {
    $body = 'O seu reporte foi analisado e resolvido.';
    if ($notasAdmin) {
        $body .= "\n\nNota: " . $notasAdmin;
    } else {
        $body .= ' Obrigado por nos ajudar a melhorar!';
    }
    sendNotificationToUser(
        $conn,
        $userId,
        'Reporte Resolvido',
        $body,
        [
            'type' => 'reporte_resolvido',
        ],
        'geral'
    );
}

/**
 * Notificar instituicao que o conteudo foi rejeitado
 */
function notifyConteudoRejeitado($conn, $instituicaoId, $nomeConteudo, $tipoConteudo, $mensagem = null) {
    $body = "O seu $tipoConteudo \"$nomeConteudo\" não foi aprovado.";
    if ($mensagem) {
        $body .= " Motivo: $mensagem";
    }

    return sendNotificationToInstituicao(
        $conn,
        $instituicaoId,
        'Conteúdo Não Aprovado',
        $body,
        [
            'type' => 'conteudo_rejeitado',
            'instituicao_id' => (string)$instituicaoId,
            'tipo_conteudo' => $tipoConteudo,
        ]
    );
}
?>
