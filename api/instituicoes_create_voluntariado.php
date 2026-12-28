<?php
/**
 * ========================================
 * CONECTA-TE API - Criar Voluntariado (Instituição)
 * ========================================
 * Endpoint: instituicoes_create_voluntariado.php
 * Método: POST
 * Descrição: Instituição cria voluntariado (fica pendente aprovação)
 *
 * SQL necessário (executar se coluna não existir):
 * ALTER TABLE voluntariados ADD COLUMN publico_alvo VARCHAR(50) DEFAULT 'ajudantes' AFTER pontos_voluntariado;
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
    'localizacao',
    'tipo',
    'categoria',
    'data_inicio',
    'horario',
    'duracao_estimada',
    'vagas_disponiveis',
    'vagas_totais',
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
$localizacao = sanitize($data['localizacao']);
$tipo = sanitize($data['tipo']);
$categoria = sanitize($data['categoria']);
$data_inicio = sanitize($data['data_inicio']);
$horario = sanitize($data['horario']);
$duracao_estimada = sanitize($data['duracao_estimada']);
$vagas_disponiveis = (int)$data['vagas_disponiveis'];
$vagas_totais = (int)$data['vagas_totais'];
$responsavel = sanitize($data['responsavel']);
$organizacao = sanitize($data['organizacao']);
$contacto_email = sanitize($data['contacto_email']);
$contacto_telefone = sanitize($data['contacto_telefone']);

// Campos opcionais
$descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : null;
$data_fim = isset($data['data_fim']) ? sanitize($data['data_fim']) : null;
$requisitos = isset($data['requisitos']) ? sanitize($data['requisitos']) : null;
$beneficios = isset($data['beneficios']) ? sanitize($data['beneficios']) : null;
$tarefas = isset($data['tarefas']) ? sanitize($data['tarefas']) : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
$idade_minima = isset($data['idade_minima']) ? (int)$data['idade_minima'] : null;
$experiencia_necessaria = isset($data['experiencia_necessaria']) ? sanitize($data['experiencia_necessaria']) : 'nenhuma';
$website = isset($data['website']) ? sanitize($data['website']) : null;
$pontos_voluntariado = isset($data['pontos_voluntariado']) ? (int)$data['pontos_voluntariado'] : 20;
// publico_alvo: mapear valores do Flutter para ENUM da BD
$publico_alvo_raw = isset($data['publico_alvo']) ? sanitize($data['publico_alvo']) : 'ajudante';
$publico_alvo_map = [
    'ajudantes' => 'ajudante',
    'beneficiarios' => 'beneficiario',
    'ajudante' => 'ajudante',
    'beneficiario' => 'beneficiario',
    'todos' => 'todos'
];
$publico_alvo = isset($publico_alvo_map[$publico_alvo_raw]) ? $publico_alvo_map[$publico_alvo_raw] : 'ajudante';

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
if (strtotime($data_inicio) < strtotime(date('Y-m-d'))) {
    sendError("A data de início não pode ser no passado", 400);
}

// Validar email
validateEmail($contacto_email);

// Validar vagas
if ($vagas_disponiveis > $vagas_totais) {
    sendError("Vagas disponíveis não podem ser maiores que vagas totais", 400);
}

// ============================================
// INSERIR VOLUNTARIADO NA BD
// ============================================

$sql = "INSERT INTO voluntariados (
    instituicao_id,
    nome,
    descricao,
    descricao_curta,
    localizacao,
    tipo,
    categoria,
    data_inicio,
    data_fim,
    horario,
    duracao_estimada,
    vagas_disponiveis,
    vagas_totais,
    responsavel,
    organizacao,
    contacto_email,
    contacto_telefone,
    requisitos,
    beneficios,
    tarefas,
    imagem_url,
    idade_minima,
    experiencia_necessaria,
    website,
    pontos_voluntariado,
    publico_alvo,
    status
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pendente')";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

// idade_minima null → 0 para evitar erro com bind_param tipo 'i'
if ($idade_minima === null) $idade_minima = 0;

// Tipos: i=int, s=string (26 params, 26 chars)
// instituicao_id(i) nome(s) descricao(s) descricao_curta(s) localizacao(s)
// tipo(s) categoria(s) data_inicio(s) data_fim(s) horario(s)
// duracao_estimada(s) vagas_disponiveis(i) vagas_totais(i) responsavel(s) organizacao(s)
// contacto_email(s) contacto_telefone(s) requisitos(s) beneficios(s) tarefas(s)
// imagem_url(s) idade_minima(i) experiencia_necessaria(s) website(s) pontos_voluntariado(i) publico_alvo(s)
$stmt->bind_param(
    "issssssssssiissssssssissis",
    $instituicao_id,
    $nome,
    $descricao,
    $descricao_curta,
    $localizacao,
    $tipo,
    $categoria,
    $data_inicio,
    $data_fim,
    $horario,
    $duracao_estimada,
    $vagas_disponiveis,
    $vagas_totais,
    $responsavel,
    $organizacao,
    $contacto_email,
    $contacto_telefone,
    $requisitos,
    $beneficios,
    $tarefas,
    $imagem_url,
    $idade_minima,
    $experiencia_necessaria,
    $website,
    $pontos_voluntariado,
    $publico_alvo
);

if (!$stmt->execute()) {
    $error = $stmt->error;
    $stmt->close();
    sendError("Erro ao criar voluntariado: " . $error, 500);
}

$voluntariado_id = $conn->insert_id;
$stmt->close();

// Notificar admin por email
try {
    require_once __DIR__ . '/admin_email_notify.php';
    notifyAdminNovoConteudo($conn, 'voluntariado', $nome, $instituicao['nome']);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin: " . $e->getMessage());
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'id' => $voluntariado_id,
    'nome' => $nome,
    'instituicao' => $instituicao['nome'],
    'status' => 'pendente',
    'mensagem' => 'Voluntariado criado com sucesso! Aguarde aprovação do administrador para aparecer na aplicação.'
], 'Voluntariado criado com sucesso', 201);

?>