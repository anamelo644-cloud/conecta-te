<?php
// reset_password.php - Redefinir password
require_once 'api_config.php';

requirePost();

$data = getJsonInput();

if (!isset($data['email']) || !isset($data['new_password'])) {
    sendError('Dados incompletos', 400);
}
// Aceitar 'token' ou 'code' como nome do campo (compatibilidade com Flutter)
if (!isset($data['token']) && !isset($data['code'])) {
    sendError('Código de verificação em falta', 400);
}

$email = trim($data['email']);
$token = trim($data['token'] ?? $data['code'] ?? '');
$newPassword = $data['new_password'];

if (empty($token)) {
    sendError('Token de verificação em falta', 400);
}

// Validar comprimento minimo da nova password
validatePassword($newPassword, 6);

// Verificar token (gerado pelo verify_reset_code.php)
$stmt = $conn->prepare("SELECT email FROM password_reset_codes WHERE token = ? AND token_expiry > NOW()");
$stmt->bind_param("s", $token);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    sendError('Código inválido ou expirado', 400);
}

// Usar o email associado ao token na BD (não o enviado pelo cliente)
$resetData = $result->fetch_assoc();
$email = $resetData['email'];
$stmt->close();

// Actualizar password em ambas as tabelas (se o email existir)
$hashedPassword = hashPassword($newPassword);
$updated = false;

$stmt = $conn->prepare("UPDATE utilizadores SET password = ? WHERE email = ?");
$stmt->bind_param("ss", $hashedPassword, $email);
$stmt->execute();
if ($stmt->affected_rows > 0) {
    $updated = true;
}
$stmt->close();

$stmt = $conn->prepare("UPDATE instituicoes SET password = ? WHERE email = ?");
$stmt->bind_param("ss", $hashedPassword, $email);
$stmt->execute();
if ($stmt->affected_rows > 0) {
    $updated = true;
}
$stmt->close();

if ($updated) {
    // Apagar código usado
    $stmt = $conn->prepare("DELETE FROM password_reset_codes WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $stmt->close();

    sendSuccess([], 'Password alterada com sucesso');
} else {
    sendError('Erro ao atualizar password', 500);
}

$conn->close();
?>
