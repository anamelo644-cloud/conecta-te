<?php
/**
 * ========================================
 * CONECTA-TE API - Criar Reporte
 * ========================================
 * Endpoint: reportes_create.php
 * Método: POST
 * Descrição: Utilizador submete reporte de problema ou conteúdo inapropriado
 */

require_once 'api_config.php';

// Criar tabela se não existir
$conn->query("CREATE TABLE IF NOT EXISTS reportes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT DEFAULT NULL,
    id_instituicao INT DEFAULT NULL,
    origem VARCHAR(20) DEFAULT 'utilizador',
    tipo VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    id_conteudo INT DEFAULT NULL,
    tipo_conteudo VARCHAR(50) DEFAULT NULL,
    estado VARCHAR(50) DEFAULT 'pendente',
    notas_admin TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)");

// Adicionar colunas se não existirem (para tabelas já criadas)
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS id_instituicao INT DEFAULT NULL");
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS origem VARCHAR(20) DEFAULT 'utilizador'");
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS imagem_url VARCHAR(500) DEFAULT NULL");

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

// ============================================
// AUTENTICAÇÃO (utilizador OU instituição)
// ============================================

$utilizadorId = null;
$instituicaoId = null;
$origem = 'utilizador';
$nomeReportador = 'Utilizador';

// Tentar autenticação de utilizador primeiro
$headers = getallheaders();
$authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? '';
$token = '';
if (!empty($authHeader) && strpos($authHeader, 'Bearer ') === 0) {
    $token = substr($authHeader, 7);
}

if (!empty($token)) {
    // Tentar como utilizador
    $stmt = $conn->prepare("SELECT id, nome, email FROM utilizadores WHERE auth_token = ? AND token_expiry > NOW() AND (conta_eliminada = 0 OR conta_eliminada IS NULL)");
    $stmt->bind_param("s", $token);
    $stmt->execute();
    $result = $stmt->get_result();
    if ($result->num_rows > 0) {
        $authUser = $result->fetch_assoc();
        $utilizadorId = (int)$authUser['id'];
        $nomeReportador = $authUser['nome'];
        $origem = 'utilizador';
    }
    $stmt->close();

    // Se não encontrou utilizador, tentar como instituição
    if ($utilizadorId === null) {
        $stmt = $conn->prepare("SELECT id, nome, email FROM instituicoes WHERE auth_token = ? AND token_expiry > NOW() AND ativo = 1");
        $stmt->bind_param("s", $token);
        $stmt->execute();
        $result = $stmt->get_result();
        if ($result->num_rows > 0) {
            $authInst = $result->fetch_assoc();
            $instituicaoId = (int)$authInst['id'];
            $nomeReportador = $authInst['nome'];
            $origem = 'instituicao';
        }
        $stmt->close();
    }
}

if ($utilizadorId === null && $instituicaoId === null) {
    sendError("Token de autenticação inválido ou expirado", 401);
}

// ============================================
// DADOS
// ============================================

$data = getJsonInput();

$requiredFields = ['tipo', 'descricao'];
$missing = [];
foreach ($requiredFields as $field) {
    if (!isset($data[$field]) || trim((string)$data[$field]) === '') {
        $missing[] = $field;
    }
}
if (!empty($missing)) {
    sendError("Campos obrigatórios em falta: " . implode(', ', $missing), 400);
}

$tipo = sanitize($data['tipo']);
if (!in_array($tipo, ['conteudo_inapropriado', 'erro', 'outro'])) {
    sendError("Tipo inválido. Use: conteudo_inapropriado, erro ou outro.", 400);
}

$descricao = sanitize($data['descricao']);
$id_conteudo = isset($data['id_conteudo']) ? (int)$data['id_conteudo'] : null;
$tipo_conteudo = isset($data['tipo_conteudo']) ? sanitize($data['tipo_conteudo']) : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;

// ============================================
// INSERIR
// ============================================

$sql = "INSERT INTO reportes (id_utilizador, id_instituicao, origem, tipo, descricao, id_conteudo, tipo_conteudo, imagem_url)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
$stmt = $conn->prepare($sql);
if (!$stmt) sendError("Erro interno.", 500);

$stmt->bind_param("iisssiss", $utilizadorId, $instituicaoId, $origem, $tipo, $descricao, $id_conteudo, $tipo_conteudo, $imagem_url);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao guardar reporte.", 500);
}

$id = $conn->insert_id;
$stmt->close();

// Notificar admin por email
try {
    require_once __DIR__ . '/admin_email_notify.php';
    notifyAdminNovoReporte($conn, $nomeReportador, $tipo, $descricao);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin sobre reporte: " . $e->getMessage());
}

sendSuccess(['id' => $id], "Reporte enviado com sucesso! A equipa irá analisar.", 201);
?>
