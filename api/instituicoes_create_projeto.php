<?php
/**
 * ========================================
 * CONECTA-TE API - Criar Projeto (Instituição)
 * ========================================
 * Endpoint: instituicoes_create_projeto.php
 * Método: POST
 * Descrição: Instituição cria projeto social (fica pendente aprovação)
 */

require_once 'api_config.php';

// Verificar método HTTP
if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

// Autenticação por token
$authInst = requireInstituicaoAuth($conn);

// ============================================
// OBTER E VALIDAR DADOS
// ============================================

$data = getJsonInput();

// Campos obrigatórios
$requiredFields = [
    'nome',
    'descricao',
    'responsavel',
    'organizacao',
    'contacto_email',
    'contacto_telefone'
];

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
$nome = sanitize($data['nome']);
$descricao = sanitize($data['descricao']);
$responsavel = sanitize($data['responsavel']);
$organizacao = sanitize($data['organizacao']);
$contacto_email = sanitize($data['contacto_email']);
$contacto_telefone = sanitize($data['contacto_telefone']);

// Campos opcionais
$descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : null;
$localizacao = isset($data['localizacao']) ? sanitize($data['localizacao']) : null;
$tipo = isset($data['tipo']) ? sanitize($data['tipo']) : null;
$data_inicio = isset($data['data_inicio']) ? sanitize($data['data_inicio']) : null;
$data_fim = isset($data['data_fim']) ? sanitize($data['data_fim']) : null;
$website = isset($data['website']) ? sanitize($data['website']) : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
$publico_alvo = isset($data['publico_alvo']) ? sanitize($data['publico_alvo']) : null;
// Mapear publico_alvo para o ENUM 'destinatario' da BD
$destinatario_map = [
    'ajudantes' => 'ajudante',
    'beneficiarios' => 'beneficiario',
    'ajudante' => 'ajudante',
    'beneficiario' => 'beneficiario',
    'todos' => 'todos'
];
$destinatario = isset($destinatario_map[$publico_alvo]) ? $destinatario_map[$publico_alvo] : 'ajudante';
$objetivos = isset($data['objetivos']) ? sanitize($data['objetivos']) : null;
$tarefas = isset($data['tarefas']) ? sanitize($data['tarefas']) : null;
$requisitos = isset($data['requisitos']) ? sanitize($data['requisitos']) : null;

// ============================================
// VALIDAÇÕES
// ============================================

// Verificar se instituição existe e está ativa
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
    sendError("Instituição não está ativa. Aguarde aprovação do administrador.", 403);
}

// Validar email
validateEmail($contacto_email);

// Validar datas (se fornecidas)
if ($data_inicio && strtotime($data_inicio) < strtotime(date('Y-m-d'))) {
    sendError("A data de início não pode ser no passado", 400);
}

if ($data_inicio && $data_fim && strtotime($data_fim) < strtotime($data_inicio)) {
    sendError("A data de fim não pode ser anterior à data de início", 400);
}

// ============================================
// INSERIR PROJETO NA BD
// ============================================

$sql = "INSERT INTO projetos (
    instituicao_id,
    nome,
    descricao,
    descricao_curta,
    localizacao,
    tipo,
    data_inicio,
    data_fim,
    responsavel,
    organizacao,
    contacto_email,
    contacto_telefone,
    website,
    imagem_url,
    publico_alvo,
    destinatario,
    objetivos,
    tarefas,
    requisitos,
    status
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pendente')";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

// Tipos: i=int, s=string (19 params, 19 chars)
$stmt->bind_param(
    "issssssssssssssssss",
    $instituicao_id,
    $nome,
    $descricao,
    $descricao_curta,
    $localizacao,
    $tipo,
    $data_inicio,
    $data_fim,
    $responsavel,
    $organizacao,
    $contacto_email,
    $contacto_telefone,
    $website,
    $imagem_url,
    $publico_alvo,
    $destinatario,
    $objetivos,
    $tarefas,
    $requisitos
);

if (!$stmt->execute()) {
    $error = $stmt->error;
    $stmt->close();
    sendError("Erro ao criar projeto: " . $error, 500);
}

$projeto_id = $conn->insert_id;
$stmt->close();

// Notificar admin por email
try {
    require_once __DIR__ . '/admin_email_notify.php';
    notifyAdminNovoConteudo($conn, 'projeto', $nome, $instituicao['nome']);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin: " . $e->getMessage());
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'id' => $projeto_id,
    'nome' => $nome,
    'instituicao' => $instituicao['nome'],
    'status' => 'pendente',
    'mensagem' => 'Projeto criado com sucesso! Aguarde aprovação do administrador para aparecer na aplicação.'
], 'Projeto criado com sucesso', 201);

?>