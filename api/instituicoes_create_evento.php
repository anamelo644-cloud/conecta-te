<?php
/**
 * ========================================
 * CONECTA-TE API - Criar Evento (Instituição)
 * ========================================
 * Endpoint: instituicoes_create_evento.php
 * Método: POST
 * Descrição: Instituição cria evento (fica pendente aprovação)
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
    'data',
    'hora',
    'localizacao',
    'tipo'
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
$data_evento = sanitize($data['data']);
$hora = sanitize($data['hora']);
$localizacao = sanitize($data['localizacao']);
$tipo = sanitize($data['tipo']);

// Campos opcionais
$site_inscricao = isset($data['site_inscricao']) ? sanitize($data['site_inscricao']) : null;
$evento_pago = isset($data['evento_pago']) ? (int)$data['evento_pago'] : 0;
$preco = isset($data['preco']) ? (float)$data['preco'] : null;
$id_categoria = isset($data['id_categoria']) ? (int)$data['id_categoria'] : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
$responsavel = isset($data['responsavel']) ? sanitize($data['responsavel']) : null;
$organizacao = isset($data['organizacao']) ? sanitize($data['organizacao']) : null;
$contacto_email = isset($data['contacto_email']) ? sanitize($data['contacto_email']) : null;
$contacto_telefone = isset($data['contacto_telefone']) ? sanitize($data['contacto_telefone']) : null;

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

// Validar data (não pode ser no passado)
if (strtotime($data_evento) < strtotime(date('Y-m-d'))) {
    sendError("A data do evento não pode ser no passado", 400);
}

// Validar tipo (aceitar maiúsculas/minúsculas)
$tipo = strtolower($tipo);
$tipos_validos = ['cultural', 'desportivo', 'social', 'educacional', 'educativo', 'ambiental', 'solidario', 'solidário', 'outro'];
if (!in_array($tipo, $tipos_validos)) {
    sendError("Tipo de evento inválido. Valores válidos: " . implode(', ', $tipos_validos), 400);
}

// ============================================
// INSERIR EVENTO NA BD
// ============================================

$sql = "INSERT INTO eventos (
    instituicao_id,
    nome,
    descricao,
    localizacao,
    tipo,
    data,
    hora,
    id_categoria,
    site_inscricao,
    evento_pago,
    preco,
    imagem_url,
    responsavel,
    organizacao,
    contacto_email,
    contacto_telefone,
    status
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pendente')";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

$stmt->bind_param(
    "issssssisidsssss",
    $instituicao_id,
    $nome,
    $descricao,
    $localizacao,
    $tipo,
    $data_evento,
    $hora,
    $id_categoria,
    $site_inscricao,
    $evento_pago,
    $preco,
    $imagem_url,
    $responsavel,
    $organizacao,
    $contacto_email,
    $contacto_telefone
);

if (!$stmt->execute()) {
    $error = $stmt->error;
    $stmt->close();
    sendError("Erro ao criar evento: " . $error, 500);
}

$evento_id = $conn->insert_id;
$stmt->close();

// Notificar admin por email
try {
    require_once __DIR__ . '/admin_email_notify.php';
    notifyAdminNovoConteudo($conn, 'evento', $nome, $instituicao['nome']);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin: " . $e->getMessage());
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'id' => $evento_id,
    'nome' => $nome,
    'instituicao' => $instituicao['nome'],
    'status' => 'pendente',
    'mensagem' => 'Evento criado com sucesso! Aguarde aprovação do administrador para aparecer na aplicação.'
], 'Evento criado com sucesso', 201);

?>