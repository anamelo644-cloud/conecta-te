<?php
/**
 * ========================================
 * CONECTA-TE API - Verificar Estado do Email
 * ========================================
 * Endpoint: check_email_verified.php
 * Método: GET
 * Query: ?user_id=123
 */

require_once 'api_config.php';

requireGet();

$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

// Verificar se coluna existe
$checkCol = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
if (!$checkCol || $checkCol->num_rows === 0) {
    sendSuccess(['verified' => false], "Email não verificado", 200);
}

$stmt = $conn->prepare("SELECT email_verificado FROM utilizadores WHERE id = ?");
$stmt->bind_param("i", $userId);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    sendError("Utilizador não encontrado", 404);
}

$row = $result->fetch_assoc();
$stmt->close();

sendSuccess(
    ['verified' => (bool)$row['email_verificado']],
    "Estado de verificação carregado",
    200
);
?>
