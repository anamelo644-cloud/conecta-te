<?php
/**
 * ========================================
 * CONECTA-TE API - Alterar Palavra-passe (Instituição)
 * ========================================
 * Endpoint: instituicoes_change_password.php
 * Método: POST
 * Descrição: Permite à instituição alterar a sua palavra-passe
 *            após verificação da palavra-passe actual.
 */
require_once 'api_config.php';

requirePost();

$data = getJsonInput();

// A instituição vem sempre do token de sessão, nunca do que a app envia
$authInst = requireInstituicaoAuth($conn);
$instituicao_id = (int)$authInst['id'];

// Aceitar 'current_password' ou 'password' como palavra-passe atual
$currentPassword = $data['current_password'] ?? $data['password'] ?? null;
$newPassword = $data['new_password'] ?? $data['nova_password'] ?? $data['nova_senha'] ?? null;

if (empty($currentPassword) || empty($newPassword)) {
    sendError('Palavra-passe atual e nova sao obrigatorias', 400);
}

if (strlen($newPassword) < 6) {
    sendError('A nova palavra-passe deve ter pelo menos 6 caracteres', 400);
}

// Verificar palavra-passe atual
$stmt = $conn->prepare("SELECT password FROM instituicoes WHERE id = ?");
$stmt->bind_param("i", $instituicao_id);
$stmt->execute();
$result = $stmt->get_result();
$institution = $result->fetch_assoc();
$stmt->close();

// Mensagem generica para nao revelar se o ID existe ou nao
if (!$institution || !verifyPassword($currentPassword, $institution['password'])) {
    sendError('Credenciais incorrectas', 401);
}

// Atualizar para nova palavra-passe
$hashedPassword = hashPassword($newPassword);
$stmt = $conn->prepare("UPDATE instituicoes SET password = ? WHERE id = ?");
$stmt->bind_param("si", $hashedPassword, $instituicao_id);

if ($stmt->execute()) {
    logActivity('INSTITUTION_PASSWORD_CHANGED', ['instituicao_id' => $instituicao_id]);
    sendSuccess([], 'Palavra-passe alterada com sucesso');
} else {
    sendError('Erro ao atualizar palavra-passe', 500);
}

$stmt->close();
?>
