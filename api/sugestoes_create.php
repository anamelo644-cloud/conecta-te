<?php
/**
 * ========================================
 * CONECTA-TE API - Criar Sugestão
 * ========================================
 * Endpoint: sugestoes_create.php
 * Método: POST
 * Descrição: Utilizador submete sugestão de novo local/conteúdo
 */

require_once 'api_config.php';

// Criar tabela se não existir
$conn->query("CREATE TABLE IF NOT EXISTS sugestoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    localizacao VARCHAR(255),
    website VARCHAR(255),
    imagem_url VARCHAR(500),
    estado VARCHAR(50) DEFAULT 'pendente',
    notas_admin TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_utilizador) REFERENCES utilizadores(id)
)");

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

// ============================================
// AUTENTICAÇÃO
// ============================================

$authUser = requireAuth($conn);
$utilizadorId = (int)$authUser['id'];

// ============================================
// DADOS
// ============================================

$data = getJsonInput();

$requiredFields = ['tipo', 'nome', 'descricao'];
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
if (!in_array($tipo, ['voluntariado', 'projeto', 'donativo'])) {
    sendError("Tipo inválido. Use: voluntariado, projeto ou donativo.", 400);
}

$nome       = sanitize($data['nome']);
$descricao  = sanitize($data['descricao']);
$localizacao = isset($data['localizacao']) ? sanitize($data['localizacao']) : null;
$website    = isset($data['website'])    ? sanitize($data['website'])    : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;

// ============================================
// INSERIR
// ============================================

$sql = "INSERT INTO sugestoes (id_utilizador, tipo, nome, descricao, localizacao, website, imagem_url)
        VALUES (?, ?, ?, ?, ?, ?, ?)";
$stmt = $conn->prepare($sql);
if (!$stmt) sendError("Erro interno.", 500);

$stmt->bind_param("issssss", $utilizadorId, $tipo, $nome, $descricao, $localizacao, $website, $imagem_url);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao guardar sugestão.", 500);
}

$id = $conn->insert_id;
$stmt->close();

// Notificar admin por email
try {
    require_once __DIR__ . '/admin_email_notify.php';
    $nomeUser = $authUser['nome'] ?? 'Utilizador';
    notifyAdminNovaSugestao($conn, $nomeUser, $nome, $descricao);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin sobre sugestão: " . $e->getMessage());
}

sendSuccess(['id' => $id], "Sugestão enviada com sucesso! Obrigado pela contribuição.", 201);
?>
