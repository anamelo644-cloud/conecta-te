<?php
/**
 * ========================================
 * CONECTA-TE API - Alterar Palavra-passe (Utilizador)
 * ========================================
 * Endpoint: change_password.php
 * Método: POST
 * Descrição: Permite ao utilizador alterar a sua palavra-passe
 *            após verificação da palavra-passe actual.
 */
require_once 'api_config.php';

requirePost();

// Autenticação por token
$authUser = requireAuth($conn);

$data = getJsonInput();

$id = (int)$authUser['id'];
$currentPassword = $data['current_password'] ?? null;
$newPassword = $data['new_password'] ?? null;

// Validar campos obrigatórios
validateRequired($data, ['current_password', 'new_password']);

// Validar nova password
validatePassword($newPassword, 6);

// Verificar palavra-passe atual
$stmt = $conn->prepare("SELECT password FROM utilizadores WHERE id = ?");
$stmt->bind_param("i", $id);
$stmt->execute();
$result = $stmt->get_result();
$user = $result->fetch_assoc();
$stmt->close();

if (!$user) {
    sendError('Utilizador não encontrado', 404);
}

if (!verifyPassword($currentPassword, $user['password'])) {
    sendError('Palavra-passe atual incorreta', 401);
}

// Atualizar para nova palavra-passe
$hashedPassword = hashPassword($newPassword);
$stmt = $conn->prepare("UPDATE utilizadores SET password = ? WHERE id = ?");
$stmt->bind_param("si", $hashedPassword, $id);

if ($stmt->execute()) {
    logActivity('PASSWORD_CHANGED', ['user_id' => $id]);
    sendSuccess([], 'Palavra-passe alterada com sucesso');
} else {
    sendError('Erro ao atualizar palavra-passe', 500);
}

$stmt->close();
?>