<?php
/**
 * CONECTA-TE API - Eliminar Conta
 * Soft delete: marca conta como eliminada
 * Dados são eliminados após 30 dias
 */

require_once 'api_config.php';

requirePost();

// Verificar autenticação
$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

// Soft delete: marcar conta como eliminada
$stmt = $conn->prepare("UPDATE utilizadores SET conta_eliminada = 1, data_eliminacao = NOW(), auth_token = NULL WHERE id = ?");
$stmt->bind_param("i", $userId);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao eliminar conta", 500);
}

$stmt->close();

logActivity("ACCOUNT_DELETED", [
    'user_id' => $userId,
    'email' => $authUser['email']
]);

sendSuccess(null, "Conta eliminada com sucesso. Os seus dados serão removidos num prazo de 30 dias.", 200);
