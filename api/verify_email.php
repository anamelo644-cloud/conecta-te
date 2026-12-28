<?php
/**
 * ========================================
 * CONECTA-TE API - Verificar Código de Email
 * ========================================
 * Endpoint: verify_email.php
 * Método: POST
 * Body: { "code": "123456" }
 */

require_once 'api_config.php';

requirePost();

$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

$data = getJsonInput();
validateRequired($data, ['code']);

$codigo = sanitize($data['code']);

if (!preg_match('/^\d{6}$/', $codigo)) {
    sendError("Código inválido. Deve ter 6 dígitos numéricos.", 400);
}

// Verificar código válido
$stmt = $conn->prepare("
    SELECT id FROM email_verificacao
    WHERE id_utilizador = ?
      AND codigo = ?
      AND utilizado = 0
      AND expira_em > NOW()
    ORDER BY criado_em DESC
    LIMIT 1
");
$stmt->bind_param("is", $userId, $codigo);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    sendError("Código inválido ou expirado. Solicita um novo código.", 400);
}

$verificacao = $result->fetch_assoc();
$stmt->close();

// Marcar código como utilizado
$stmtUpdate = $conn->prepare("UPDATE email_verificacao SET utilizado = 1 WHERE id = ?");
$stmtUpdate->bind_param("i", $verificacao['id']);
$stmtUpdate->execute();
$stmtUpdate->close();

// Adicionar coluna email_verificado se não existir
$checkCol = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
if ($checkCol && $checkCol->num_rows === 0) {
    $conn->query("ALTER TABLE utilizadores ADD COLUMN email_verificado TINYINT(1) DEFAULT 0 AFTER email");
}

$stmtVerify = $conn->prepare("UPDATE utilizadores SET email_verificado = 1 WHERE id = ?");
$stmtVerify->bind_param("i", $userId);
$stmtVerify->execute();
$stmtVerify->close();

logActivity("EMAIL_VERIFICADO", ['user_id' => $userId]);

// Notificar admin agora que a conta está verificada
try {
    $stmtUser = $conn->prepare("SELECT nome, email, tipo FROM utilizadores WHERE id = ?");
    $stmtUser->bind_param("i", $userId);
    $stmtUser->execute();
    $userRow = $stmtUser->get_result()->fetch_assoc();
    $stmtUser->close();

    if ($userRow) {
        require_once __DIR__ . '/admin_email_notify.php';
        notifyAdminNovoUtilizador($conn, $userRow['nome'], $userRow['email'], $userRow['tipo']);
    }
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin após verificação: " . $e->getMessage());
}

sendSuccess(null, "Email verificado com sucesso! Bem-vindo(a) ao Conecta-te.", 200);
?>
