<?php
/**
 * CONECTA-TE API - Eliminar Conta de Instituição
 * Desativa a conta (ativo = 0) e limpa o token de autenticação.
 */

require_once 'api_config.php';

requirePost();

$inst = requireInstituicaoAuth($conn);
$instId = (int)$inst['id'];

// Desativar conta e revogar token
$stmt = $conn->prepare("UPDATE instituicoes SET ativo = 0, auth_token = NULL, token_expiry = NULL WHERE id = ?");
$stmt->bind_param("i", $instId);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao eliminar conta da instituição", 500);
}

$stmt->close();

logActivity("INSTITUTION_ACCOUNT_DELETED", [
    'institution_id' => $instId,
    'email'          => $inst['email'],
]);

sendSuccess(null, "Conta eliminada com sucesso.", 200);
