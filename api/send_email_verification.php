<?php
/**
 * ========================================
 * CONECTA-TE API - Enviar Verificação de Email
 * ========================================
 * Endpoint: send_email_verification.php
 * Método: POST
 * Body: { "user_id": int }
 */

require_once 'api_config.php';
require_once __DIR__ . '/enviar_email.php';

requirePost();

$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

// Criar tabela de verificação se não existir
$conn->query("CREATE TABLE IF NOT EXISTS email_verificacao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT NOT NULL,
    codigo VARCHAR(6) NOT NULL,
    expira_em DATETIME NOT NULL,
    utilizado TINYINT(1) DEFAULT 0,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_utilizador (id_utilizador)
)");

// Buscar email do utilizador
$stmtUser = $conn->prepare("SELECT email, nome FROM utilizadores WHERE id = ?");
$stmtUser->bind_param("i", $userId);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();

if ($resultUser->num_rows === 0) {
    $stmtUser->close();
    sendError("Utilizador não encontrado", 404);
}

$user = $resultUser->fetch_assoc();
$stmtUser->close();

// Invalidar códigos anteriores
$stmtInvalidar = $conn->prepare("UPDATE email_verificacao SET utilizado = 1 WHERE id_utilizador = ? AND utilizado = 0");
$stmtInvalidar->bind_param("i", $userId);
$stmtInvalidar->execute();
$stmtInvalidar->close();

// Gerar código de 6 dígitos
$codigo = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

// Usar NOW() do MySQL para a expiração — evita mismatch de timezone entre PHP e MySQL
$stmtInsert = $conn->prepare("INSERT INTO email_verificacao (id_utilizador, codigo, expira_em) VALUES (?, ?, NOW() + INTERVAL 15 MINUTE)");
$stmtInsert->bind_param("is", $userId, $codigo);
$stmtInsert->execute();
$stmtInsert->close();

// Construir email
$conteudo = '
    <h2>Verifica o teu email</h2>
    <p>Olá <strong>' . htmlspecialchars($user['nome']) . '</strong>,</p>
    <p>Obrigado por criares a tua conta no <strong>Conecta-te</strong>!</p>
    <p>Para ativares a tua conta, introduz o seguinte código na aplicação:</p>

    <div class="code-box">
        <p style="margin: 0 0 8px; color: #666; font-size: 14px;">Código de verificação:</p>
        <div class="code">' . $codigo . '</div>
        <p style="margin: 10px 0 0; color: #999; font-size: 12px;">Válido durante 15 minutos</p>
    </div>

    <p>Se não criaste esta conta, ignora este email.</p>
    <p style="color: #888; font-size: 13px;">Verifica também a pasta de spam se não encontrares este email.</p>';

$corpoEmail = emailTemplate('Verificação de Email', $conteudo);

$enviado = enviarEmail($user['email'], 'Conecta-te — Verifica o teu email', $corpoEmail, $user['nome']);

if ($enviado) {
    sendSuccess(
        ['email' => substr($user['email'], 0, 3) . '***' . strstr($user['email'], '@')],
        "Código de verificação enviado para o teu email",
        200
    );
} else {
    sendError("Não foi possível enviar o email de verificação. Tenta novamente.", 500);
}
?>
