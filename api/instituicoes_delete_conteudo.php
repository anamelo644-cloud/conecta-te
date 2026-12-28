<?php
/**
 * ========================================
 * CONECTA-TE API - Eliminar Conteúdo (Instituição)
 * ========================================
 * Endpoint: instituicoes_delete_conteudo.php
 * Método: DELETE
 * Descrição: Elimina evento/voluntariado/projeto (soft delete)
 */

require_once 'api_config.php';

// Verificar método HTTP
if (getRequestMethod() !== 'DELETE') {
    sendError("Método não permitido. Use DELETE.", 405);
}

// Autenticação por token
$authInst = requireInstituicaoAuth($conn);

// ============================================
// OBTER E VALIDAR DADOS
// ============================================

$data = getJsonInput();

// Campos obrigatórios
$requiredFields = ['tipo_conteudo', 'conteudo_id'];

$missing = [];
foreach ($requiredFields as $field) {
    if (!isset($data[$field]) || (is_string($data[$field]) && trim($data[$field]) === '')) {
        $missing[] = $field;
    }
}

if (!empty($missing)) {
    sendError("Campos obrigatórios em falta: " . implode(', ', $missing), 400);
}

// ID da instituição vem do token (seguro)
$instituicao_id = (int)$authInst['id'];
$tipo_conteudo = sanitize($data['tipo_conteudo']); // 'evento', 'voluntariado', 'projeto'
$conteudo_id = (int)$data['conteudo_id'];

// Validar tipo de conteúdo
if (!in_array($tipo_conteudo, ['evento', 'voluntariado', 'projeto', 'donativo'])) {
    sendError("Tipo de conteúdo inválido. Use: evento, voluntariado, projeto ou donativo", 400);
}

// ============================================
// VERIFICAR SE INSTITUIÇÃO EXISTE E ESTÁ ATIVA
// ============================================

$sqlCheckInst = "SELECT id, nome, ativo FROM instituicoes WHERE id = ?";
$stmtCheck = $conn->prepare($sqlCheckInst);

if (!$stmtCheck) {
    sendError("Erro interno do servidor", 500);
}

$stmtCheck->bind_param("i", $instituicao_id);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows === 0) {
    $stmtCheck->close();
    sendError("Instituição não encontrada", 404);
}

$instituicao = $resultCheck->fetch_assoc();
$stmtCheck->close();

if (!$instituicao['ativo']) {
    sendError("Instituição não está ativa", 403);
}

// ============================================
// DETERMINAR TABELA E VERIFICAR PROPRIEDADE
// ============================================

$tabela = '';
switch ($tipo_conteudo) {
    case 'evento':
        $tabela = 'eventos';
        break;
    case 'voluntariado':
        $tabela = 'voluntariados';
        break;
    case 'projeto':
        $tabela = 'projetos';
        break;
    case 'donativo':
        $tabela = 'donativos';
        break;
}

// Garantir que a coluna deleted_at existe na tabela
$conn->query("ALTER TABLE $tabela ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");

// Verificar se o conteúdo existe e pertence à instituição
$sqlCheckConteudo = "SELECT id, nome FROM $tabela WHERE id = ? AND instituicao_id = ? AND (deleted_at IS NULL)";
$stmtCheckConteudo = $conn->prepare($sqlCheckConteudo);

if (!$stmtCheckConteudo) {
    sendError("Erro interno do servidor", 500);
}

$stmtCheckConteudo->bind_param("ii", $conteudo_id, $instituicao_id);
$stmtCheckConteudo->execute();
$resultCheckConteudo = $stmtCheckConteudo->get_result();

if ($resultCheckConteudo->num_rows === 0) {
    $stmtCheckConteudo->close();
    sendError("Conteúdo não encontrado ou não pertence a esta instituição", 404);
}

$conteudo = $resultCheckConteudo->fetch_assoc();
$stmtCheckConteudo->close();

// ============================================
// SOFT DELETE (Marcar deleted_at)
// ============================================

$sql = "UPDATE $tabela SET deleted_at = NOW() WHERE id = ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

$stmt->bind_param("i", $conteudo_id);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao eliminar conteúdo: " . $stmt->error, 500);
}

$stmt->close();

// ============================================
// NOTIFICAR ADMIN POR EMAIL
// ============================================

$motivo = isset($data['motivo']) ? sanitize($data['motivo']) : '';

try {
    require_once __DIR__ . '/admin_email_notify.php';
    $nomeConteudo = $conteudo['nome'] ?? 'Sem nome';
    $nomeInst = $instituicao['nome'] ?? 'Instituição';
    notifyAdminConteudoEliminado($conn, $tipo_conteudo, $nomeConteudo, $nomeInst, $motivo);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin sobre eliminação: " . $e->getMessage());
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'id' => $conteudo_id,
    'nome' => $conteudo['nome'],
    'tipo_conteudo' => $tipo_conteudo,
    'mensagem' => 'Conteúdo eliminado com sucesso!'
], 200);

?>