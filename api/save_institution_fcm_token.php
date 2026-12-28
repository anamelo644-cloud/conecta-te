<?php
/**
 * ========================================
 * CONECTA-TE API - Guardar FCM Token (Instituicao)
 * ========================================
 * Endpoint: save_institution_fcm_token.php
 * Metodo: POST
 * Descricao: Guarda o token FCM da instituicao para push notifications
 */

require_once 'api_config.php';

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

// Verificar autenticação da instituição
$authInst = requireInstituicaoAuth($conn);
$instituicaoId = (int)$authInst['id'];

$data = getJsonInput();

$fcmToken = $data['fcm_token'] ?? null;
$platform = $data['platform'] ?? 'android';

if (!$fcmToken) {
    sendError("Token FCM obrigatorio", 400);
}

// Validar plataforma
$validPlatforms = ['android', 'ios', 'web'];
if (!in_array($platform, $validPlatforms)) {
    $platform = 'android';
}

// Atualizar token FCM
$stmt = $conn->prepare(
    "UPDATE instituicoes SET fcm_token = ?, fcm_platform = ?, fcm_updated_at = NOW() WHERE id = ?"
);
$stmt->bind_param("ssi", $fcmToken, $platform, $instituicaoId);

if ($stmt->execute()) {
    $stmt->close();
    sendSuccess([
        'mensagem' => 'Token FCM guardado com sucesso'
    ]);
} else {
    $stmt->close();
    sendError("Erro ao guardar token", 500);
}
?>
