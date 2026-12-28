<?php
/**
 * ========================================
 * CONECTA-TE API - Admin: Alterações de Conteúdo
 * ========================================
 * Endpoint: admin/admin_conteudo_alteracoes.php
 * Método: GET
 * Descrição: Lista o histórico de alterações de um conteúdo
 */

require_once __DIR__ . '/admin_config.php';

// Verificar autenticação admin
validarAdmin($conn);

if (getRequestMethod() !== 'GET') {
    sendError("Método não permitido. Use GET.", 405);
}

$conteudo_id = isset($_GET['conteudo_id']) ? (int)$_GET['conteudo_id'] : 0;
$tipo_conteudo = isset($_GET['tipo_conteudo']) ? sanitize($_GET['tipo_conteudo']) : '';

if ($conteudo_id <= 0 || empty($tipo_conteudo)) {
    sendError("Parâmetros conteudo_id e tipo_conteudo são obrigatórios", 400);
}

// Criar tabela se não existir
$conn->query("CREATE TABLE IF NOT EXISTS conteudo_alteracoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tipo_conteudo VARCHAR(50) NOT NULL,
    conteudo_id INT NOT NULL,
    instituicao_id INT NOT NULL,
    alteracoes JSON,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)");

// Buscar últimas 5 alterações
$stmt = $conn->prepare("SELECT ca.*, i.nome as nome_instituicao
    FROM conteudo_alteracoes ca
    LEFT JOIN instituicoes i ON ca.instituicao_id = i.id
    WHERE ca.conteudo_id = ? AND ca.tipo_conteudo = ?
    ORDER BY ca.criado_em DESC
    LIMIT 5");
$stmt->bind_param("is", $conteudo_id, $tipo_conteudo);
$stmt->execute();
$result = $stmt->get_result();

$alteracoes = [];
while ($row = $result->fetch_assoc()) {
    $alteracoes[] = $row;
}
$stmt->close();

sendSuccess($alteracoes);

?>
