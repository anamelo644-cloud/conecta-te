<?php
/**
 * ========================================
 * CONECTA-TE API - Editar Conteúdo (Instituição)
 * ========================================
 * Endpoint: instituicoes_update_conteudo.php
 * Método: PUT
 * Descrição: Edita evento/voluntariado/projeto (volta para pendente)
 */

require_once 'api_config.php';

// Verificar método HTTP
if (getRequestMethod() !== 'PUT') {
    sendError("Método não permitido. Use PUT.", 405);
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

// Garantir que a coluna deleted_at existe
$conn->query("ALTER TABLE $tabela ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");

// Verificar se o conteúdo existe e pertence à instituição (buscar todos os dados antigos)
$sqlCheckConteudo = "SELECT * FROM $tabela WHERE id = ? AND instituicao_id = ? AND (deleted_at IS NULL)";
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

$oldData = $resultCheckConteudo->fetch_assoc();
$stmtCheckConteudo->close();

// ============================================
// CONSTRUIR UPDATE DINAMICAMENTE
// ============================================

$updateFields = [];
$updateValues = [];
$updateTypes = '';

// Campos comuns a todos
if (isset($data['nome'])) {
    $updateFields[] = 'nome = ?';
    $updateValues[] = sanitize($data['nome']);
    $updateTypes .= 's';
}

if (isset($data['descricao'])) {
    $updateFields[] = 'descricao = ?';
    $updateValues[] = sanitize($data['descricao']);
    $updateTypes .= 's';
}

if (isset($data['localizacao'])) {
    $updateFields[] = 'localizacao = ?';
    $updateValues[] = sanitize($data['localizacao']);
    $updateTypes .= 's';
}

if (isset($data['tipo'])) {
    $updateFields[] = 'tipo = ?';
    $updateValues[] = sanitize($data['tipo']);
    $updateTypes .= 's';
}

// Campos específicos por tipo
if ($tipo_conteudo === 'evento') {
    if (isset($data['data'])) {
        $updateFields[] = 'data = ?';
        $updateValues[] = sanitize($data['data']);
        $updateTypes .= 's';
    }
    if (isset($data['hora'])) {
        $updateFields[] = 'hora = ?';
        $updateValues[] = sanitize($data['hora']);
        $updateTypes .= 's';
    }
    if (isset($data['site_inscricao'])) {
        $updateFields[] = 'site_inscricao = ?';
        $updateValues[] = sanitize($data['site_inscricao']);
        $updateTypes .= 's';
    }
    if (isset($data['evento_pago'])) {
        $updateFields[] = 'evento_pago = ?';
        $updateValues[] = (int)$data['evento_pago'];
        $updateTypes .= 'i';
    }
    if (isset($data['preco'])) {
        $updateFields[] = 'preco = ?';
        $updateValues[] = (float)$data['preco'];
        $updateTypes .= 'd';
    }
    if (isset($data['responsavel'])) {
        $updateFields[] = 'responsavel = ?';
        $updateValues[] = sanitize($data['responsavel']);
        $updateTypes .= 's';
    }
    if (isset($data['organizacao'])) {
        $updateFields[] = 'organizacao = ?';
        $updateValues[] = sanitize($data['organizacao']);
        $updateTypes .= 's';
    }
    if (isset($data['contacto_email'])) {
        $updateFields[] = 'contacto_email = ?';
        $updateValues[] = sanitize($data['contacto_email']);
        $updateTypes .= 's';
    }
    if (isset($data['contacto_telefone'])) {
        $updateFields[] = 'contacto_telefone = ?';
        $updateValues[] = sanitize($data['contacto_telefone']);
        $updateTypes .= 's';
    }
}

if ($tipo_conteudo === 'voluntariado') {
    if (isset($data['data_inicio'])) {
        $updateFields[] = 'data_inicio = ?';
        $updateValues[] = sanitize($data['data_inicio']);
        $updateTypes .= 's';
    }
    if (isset($data['data_fim'])) {
        $updateFields[] = 'data_fim = ?';
        $updateValues[] = sanitize($data['data_fim']);
        $updateTypes .= 's';
    }
    if (isset($data['horario'])) {
        $updateFields[] = 'horario = ?';
        $updateValues[] = sanitize($data['horario']);
        $updateTypes .= 's';
    }
    if (isset($data['vagas_disponiveis'])) {
        $updateFields[] = 'vagas_disponiveis = ?';
        $updateValues[] = (int)$data['vagas_disponiveis'];
        $updateTypes .= 'i';
    }
    if (isset($data['vagas_totais'])) {
        $updateFields[] = 'vagas_totais = ?';
        $updateValues[] = (int)$data['vagas_totais'];
        $updateTypes .= 'i';
    }
}

if ($tipo_conteudo === 'projeto') {
    if (isset($data['data_inicio'])) {
        $updateFields[] = 'data_inicio = ?';
        $updateValues[] = sanitize($data['data_inicio']);
        $updateTypes .= 's';
    }
    if (isset($data['data_fim'])) {
        $updateFields[] = 'data_fim = ?';
        $updateValues[] = sanitize($data['data_fim']);
        $updateTypes .= 's';
    }
    if (isset($data['publico_alvo'])) {
        $updateFields[] = 'publico_alvo = ?';
        $updateValues[] = sanitize($data['publico_alvo']);
        $updateTypes .= 's';
    }
    if (isset($data['objetivos'])) {
        $updateFields[] = 'objetivos = ?';
        $updateValues[] = sanitize($data['objetivos']);
        $updateTypes .= 's';
    }
}

if ($tipo_conteudo === 'donativo') {
    if (isset($data['itens_precisos'])) {
        $updateFields[] = 'itens_precisos = ?';
        $updateValues[] = sanitize($data['itens_precisos']);
        $updateTypes .= 's';
    }
    if (isset($data['como_doar'])) {
        $updateFields[] = 'como_doar = ?';
        $updateValues[] = sanitize($data['como_doar']);
        $updateTypes .= 's';
    }
    if (isset($data['horario_recepcao'])) {
        $updateFields[] = 'horario_recepcao = ?';
        $updateValues[] = sanitize($data['horario_recepcao']);
        $updateTypes .= 's';
    }
    if (isset($data['contacto_email'])) {
        $updateFields[] = 'contacto_email = ?';
        $updateValues[] = sanitize($data['contacto_email']);
        $updateTypes .= 's';
    }
    if (isset($data['contacto_telefone'])) {
        $updateFields[] = 'contacto_telefone = ?';
        $updateValues[] = sanitize($data['contacto_telefone']);
        $updateTypes .= 's';
    }
    if (isset($data['website'])) {
        $updateFields[] = 'website = ?';
        $updateValues[] = sanitize($data['website']);
        $updateTypes .= 's';
    }
}

// Se não há campos para atualizar
if (empty($updateFields)) {
    sendError("Nenhum campo para atualizar fornecido", 400);
}

// Adicionar status = 'pendente' e mensagem_admin = NULL
$updateFields[] = "status = 'pendente'";
$updateFields[] = "mensagem_admin = NULL";

// ============================================
// EXECUTAR UPDATE
// ============================================

$sql = "UPDATE $tabela SET " . implode(', ', $updateFields) . " WHERE id = ?";

// Adicionar conteudo_id aos valores e tipos
$updateValues[] = $conteudo_id;
$updateTypes .= 'i';

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

// Bind dinâmico
$stmt->bind_param($updateTypes, ...$updateValues);

if (!$stmt->execute()) {
    $stmt->close();
    sendError("Erro ao atualizar conteúdo: " . $stmt->error, 500);
}

$stmt->close();

// ============================================
// DETETAR ALTERAÇÕES E NOTIFICAR ADMIN
// ============================================

$alteracoes = [];
$camposComparar = [
    'nome' => 'Nome',
    'descricao' => 'Descrição',
    'localizacao' => 'Localização',
    'tipo' => 'Tipo/Categoria',
    'data' => 'Data',
    'hora' => 'Hora',
    'data_inicio' => 'Data Início',
    'data_fim' => 'Data Fim',
    'horario' => 'Horário',
    'vagas_disponiveis' => 'Vagas Disponíveis',
    'vagas_totais' => 'Vagas Totais',
    'publico_alvo' => 'Público Alvo',
    'objetivos' => 'Objetivos',
    'site_inscricao' => 'Site Inscrição',
    'evento_pago' => 'Evento Pago',
    'preco' => 'Preço',
    'itens_precisos' => 'Itens Precisos',
    'como_doar' => 'Como Doar',
    'horario_recepcao' => 'Horário Receção',
    'contacto_email' => 'Email Contacto',
    'contacto_telefone' => 'Telefone Contacto',
    'website' => 'Website',
];

foreach ($camposComparar as $campo => $label) {
    if (isset($data[$campo]) && isset($oldData[$campo])) {
        $oldVal = (string)$oldData[$campo];
        $newVal = is_string($data[$campo]) ? sanitize($data[$campo]) : (string)$data[$campo];
        if ($oldVal !== $newVal) {
            $alteracoes[] = [
                'campo' => $label,
                'antigo' => $oldVal,
                'novo' => $newVal,
            ];
        }
    }
}

// Guardar alterações como JSON no campo notas ou log
// Criar tabela de histórico de alterações se não existir
$conn->query("CREATE TABLE IF NOT EXISTS conteudo_alteracoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tipo_conteudo VARCHAR(50) NOT NULL,
    conteudo_id INT NOT NULL,
    instituicao_id INT NOT NULL,
    alteracoes JSON,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)");

if (!empty($alteracoes)) {
    $altJson = json_encode($alteracoes, JSON_UNESCAPED_UNICODE);
    $stmtAlt = $conn->prepare("INSERT INTO conteudo_alteracoes (tipo_conteudo, conteudo_id, instituicao_id, alteracoes) VALUES (?, ?, ?, ?)");
    $stmtAlt->bind_param("siis", $tipo_conteudo, $conteudo_id, $instituicao_id, $altJson);
    $stmtAlt->execute();
    $stmtAlt->close();
}

// Enviar email ao admin
try {
    require_once __DIR__ . '/admin_email_notify.php';
    $nomeConteudo = $oldData['nome'] ?? 'Sem nome';
    $nomeInst = $instituicao['nome'] ?? 'Instituição';
    notifyAdminConteudoEditado($conn, $tipo_conteudo, $nomeConteudo, $nomeInst, $alteracoes);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin sobre edição: " . $e->getMessage());
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'id' => $conteudo_id,
    'tipo_conteudo' => $tipo_conteudo,
    'status' => 'pendente',
    'alteracoes' => count($alteracoes),
    'mensagem' => 'Conteúdo atualizado com sucesso! Aguarde nova aprovação do administrador.'
], 200);

?>