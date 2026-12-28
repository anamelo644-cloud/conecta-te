<?php
/**
 * ========================================
 * CONECTA-TE API - Guardar FCM Token
 * ========================================
 * Guarda o token Firebase Cloud Messaging do dispositivo
 */

require_once 'api_config.php';

// Permitir POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendError("Método não permitido", 405);
}

$data = getJsonInput();

// Validar FCM token
if (empty($data['fcm_token'])) {
    sendError("FCM token é obrigatório", 400);
}

$fcmToken = sanitize($data['fcm_token']);
$platform = isset($data['platform']) ? sanitize($data['platform']) : 'android';

// Validar plataforma
if (!in_array($platform, ['android', 'ios', 'web'])) {
    $platform = 'android';
}

// O utilizador vem sempre do token de sessão, nunca do que a app envia
$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

// Verificar se colunas FCM existem
$checkColumns = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'fcm_token'");
if (!$checkColumns || $checkColumns->num_rows === 0) {
    sendError("Sistema de notificações não configurado. Execute o script SQL.", 500);
}

// Atualizar ou inserir FCM token
$sql = "UPDATE utilizadores SET
            fcm_token = ?,
            fcm_platform = ?,
            fcm_updated_at = NOW()
        WHERE id = ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar statement FCM", ['error' => $conn->error]);
    sendError("Erro ao guardar token", 500);
}

$stmt->bind_param("ssi", $fcmToken, $platform, $userId);

if ($stmt->execute()) {
    $stmt->close();

    // Criar configurações de notificação se a tabela existir
    $tableCheck = $conn->query("SHOW TABLES LIKE 'notificacoes_config'");
    if ($tableCheck && $tableCheck->num_rows > 0) {
        $checkConfig = $conn->prepare("SELECT id FROM notificacoes_config WHERE id_utilizador = ?");
        $checkConfig->bind_param("i", $userId);
        $checkConfig->execute();
        $configResult = $checkConfig->get_result();

        if ($configResult->num_rows === 0) {
            $insertConfig = $conn->prepare("INSERT INTO notificacoes_config (id_utilizador) VALUES (?)");
            $insertConfig->bind_param("i", $userId);
            $insertConfig->execute();
            $insertConfig->close();
        }
        $checkConfig->close();
    }

    logActivity("FCM Token guardado", [
        'user_id' => $userId,
        'platform' => $platform,
        'token_prefix' => substr($fcmToken, 0, 20) . '...'
    ]);

    sendSuccess([
        'id_utilizador' => $userId,
        'platform' => $platform,
        'token_saved' => true
    ], "Token FCM guardado com sucesso");
} else {
    $stmt->close();
    logError("Erro ao guardar FCM token", ['error' => $conn->error]);
    sendError("Erro ao guardar token", 500);
}
?>
