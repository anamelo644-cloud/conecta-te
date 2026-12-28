<?php
// verify_reset_code.php - Verificar código e gerar token
require_once 'api_config.php';

requirePost();

$data = getJsonInput();

if (!isset($data['email']) || !isset($data['code'])) {
    sendError('Email e código são obrigatórios', 400);
}

$email = trim($data['email']);
$code = trim($data['code']);

// Contar a tentativa antes de comparar, para que pedidos em simultâneo não passem do limite de 5
$stmt = $conn->prepare("UPDATE password_reset_codes SET tentativas = tentativas + 1 WHERE email = ? AND expiry > NOW() AND tentativas < 5");
$stmt->bind_param("s", $email);
$stmt->execute();
$podeTentar = $stmt->affected_rows > 0;
$stmt->close();

if (!$podeTentar) {
    sendError('Código inválido ou expirado. Pede um novo código.', 400);
}

// Verificar código
$stmt = $conn->prepare("SELECT * FROM password_reset_codes WHERE email = ? AND code = ? AND expiry > NOW()");
$stmt->bind_param("ss", $email, $code);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    sendError('Código inválido ou expirado', 400);
}
$stmt->close();

// Gerar token para reset
$token = bin2hex(random_bytes(32));
$tokenExpiry = date('Y-m-d H:i:s', strtotime('+10 minutes'));

// Atualizar com o token
$stmt = $conn->prepare("UPDATE password_reset_codes SET token = ?, token_expiry = ? WHERE email = ? AND code = ?");
$stmt->bind_param("ssss", $token, $tokenExpiry, $email, $code);
$stmt->execute();
$stmt->close();

sendSuccess(['token' => $token], 'Código verificado com sucesso');

$conn->close();
?>
