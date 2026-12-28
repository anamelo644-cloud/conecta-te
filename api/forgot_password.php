<?php
// forgot_password.php - Enviar código de recuperação por email
require_once 'api_config.php';

requirePost();

$data = getJsonInput();

if (!isset($data['email']) || trim($data['email']) === '') {
    sendError('Email é obrigatório', 400);
}

$email = trim($data['email']);

// Verificar se o email existe em utilizadores ou instituicoes
$stmt = $conn->prepare("SELECT id, nome FROM utilizadores WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

$user = null;
if ($result->num_rows > 0) {
    $user = $result->fetch_assoc();
}
$stmt->close();

// Se nao encontrou em utilizadores, verificar em instituicoes
if ($user === null) {
    $stmt = $conn->prepare("SELECT id, nome FROM instituicoes WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $user = $result->fetch_assoc();
    }
    $stmt->close();
}

// Se o email nao existe, devolver a mesma mensagem de sucesso
// (nao revelar se o email existe ou nao na base de dados)
if ($user === null) {
    sendSuccess([], 'Se o email estiver registado, receberá um código de recuperação');
}

// Criar tabela se nao existir
$conn->query("CREATE TABLE IF NOT EXISTS password_reset_codes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    code VARCHAR(6) NOT NULL,
    expiry DATETIME NOT NULL,
    token VARCHAR(64) DEFAULT NULL,
    token_expiry DATETIME DEFAULT NULL,
    tentativas INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)");

// Tabelas criadas antes desta coluna existir
$coluna = $conn->query("SHOW COLUMNS FROM password_reset_codes LIKE 'tentativas'");
if ($coluna && $coluna->num_rows === 0) {
    $conn->query("ALTER TABLE password_reset_codes ADD COLUMN tentativas INT NOT NULL DEFAULT 0");
}

// Só um código por minuto para o mesmo email
$stmt = $conn->prepare("SELECT id FROM password_reset_codes WHERE email = ? AND created_at > NOW() - INTERVAL 1 MINUTE");
$stmt->bind_param("s", $email);
$stmt->execute();
$pedidoRecente = $stmt->get_result()->num_rows > 0;
$stmt->close();
if ($pedidoRecente) {
    sendError('Já enviámos um código. Espera um minuto antes de pedir outro.', 429);
}

// Gerar codigo de 6 digitos
$code = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
$expiry = date('Y-m-d H:i:s', strtotime('+15 minutes'));

// Apagar codigos anteriores para este email
$stmt = $conn->prepare("DELETE FROM password_reset_codes WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$stmt->close();

// Inserir novo codigo
$stmt = $conn->prepare("INSERT INTO password_reset_codes (email, code, expiry) VALUES (?, ?, ?)");
$stmt->bind_param("sss", $email, $code, $expiry);

if (!$stmt->execute()) {
    $stmt->close();
    sendError('Erro ao gerar código de recuperação', 500);
}
$stmt->close();

// Enviar email através da Brevo
require_once __DIR__ . '/enviar_email.php';

$corpoEmail = "
<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>
    <h2 style='color: #2E7D32;'>Conecta-te</h2>
    <p>Olá {$user['nome']},</p>
    <p>Recebemos um pedido para redefinir a sua palavra-passe.</p>
    <p>O seu código de verificação é:</p>
    <div style='background: #f5f5f5; padding: 20px; text-align: center; font-size: 32px; letter-spacing: 8px; font-weight: bold; color: #2E7D32;'>
        {$code}
    </div>
    <p style='color: #666; font-size: 14px;'>Este código expira em 15 minutos.</p>
    <p>Se não solicitou esta alteração, ignore este email.</p>
    <hr style='border: none; border-top: 1px solid #eee;'>
    <p style='color: #999; font-size: 12px;'>Equipa Conecta-te</p>
</div>";

if (!enviarEmail($email, 'Código de Recuperação - Conecta-te', $corpoEmail, $user['nome'])) {
    logError('Falha ao enviar email de recuperação', ['email' => $email]);
    // Sem email não há código para usar: apagar, para poder pedir outro já
    $stmt = $conn->prepare("DELETE FROM password_reset_codes WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $stmt->close();
    sendError('Erro ao enviar email. Tente novamente.', 500);
}

sendSuccess([], 'Se o email estiver registado, receberá um código de recuperação');
?>
