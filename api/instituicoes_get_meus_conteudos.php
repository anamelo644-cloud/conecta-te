<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Meus Conteúdos (Instituição)
 * ========================================
 * Endpoint: instituicoes_get_meus_conteudos.php
 * Método: GET
 * Descrição: Lista todos os conteúdos (eventos/voluntariados/projetos) da instituição
 */

require_once 'api_config.php';

// Verificar método HTTP
if (getRequestMethod() !== 'GET') {
    sendError("Método não permitido. Use GET.", 405);
}

// Autenticação por token
$authInst = requireInstituicaoAuth($conn);

// ============================================
// OBTER E VALIDAR PARÂMETROS
// ============================================

// ID da instituição vem do token (seguro)
$instituicao_id = (int)$authInst['id'];

// Parâmetros opcionais de filtro
$tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null; // 'evento', 'voluntariado', 'projeto'
$status = isset($_GET['status']) ? sanitize($_GET['status']) : null; // 'pendente', 'aprovado', 'rejeitado'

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

// Garantir que a coluna deleted_at existe em todas as tabelas de conteúdo
$conn->query("ALTER TABLE eventos ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");
$conn->query("ALTER TABLE voluntariados ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");
$conn->query("ALTER TABLE projetos ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");
$conn->query("ALTER TABLE donativos ADD COLUMN IF NOT EXISTS deleted_at DATETIME DEFAULT NULL");

// ============================================
// BUSCAR EVENTOS
// ============================================

$eventos = [];

if ($tipo === null || $tipo === 'evento') {
    $sqlEventos = "SELECT
        id,
        nome,
        descricao,
        localizacao,
        tipo,
        data,
        hora,
        responsavel,
        organizacao,
        contacto_email,
        contacto_telefone,
        status,
        mensagem_admin,
        data_criacao
    FROM eventos 
    WHERE instituicao_id = ? 
    AND deleted_at IS NULL";
    
    if ($status !== null) {
        $sqlEventos .= " AND status = ?";
    }
    
    $sqlEventos .= " ORDER BY data_criacao DESC";
    
    $stmtEventos = $conn->prepare($sqlEventos);
    
    if ($stmtEventos) {
        if ($status !== null) {
            $stmtEventos->bind_param("is", $instituicao_id, $status);
        } else {
            $stmtEventos->bind_param("i", $instituicao_id);
        }
        
        $stmtEventos->execute();
        $resultEventos = $stmtEventos->get_result();
        
        while ($row = $resultEventos->fetch_assoc()) {
            $row['tipo_conteudo'] = 'evento';
            $eventos[] = $row;
        }
        
        $stmtEventos->close();
    }
}

// ============================================
// BUSCAR VOLUNTARIADOS
// ============================================

$voluntariados = [];

if ($tipo === null || $tipo === 'voluntariado') {
    $sqlVoluntariados = "SELECT 
        id,
        nome,
        descricao,
        localizacao,
        tipo,
        categoria,
        data_inicio,
        horario,
        vagas_disponiveis,
        vagas_totais,
        status,
        mensagem_admin,
        data_criacao
    FROM voluntariados 
    WHERE instituicao_id = ? 
    AND deleted_at IS NULL";
    
    if ($status !== null) {
        $sqlVoluntariados .= " AND status = ?";
    }
    
    $sqlVoluntariados .= " ORDER BY data_criacao DESC";
    
    $stmtVoluntariados = $conn->prepare($sqlVoluntariados);
    
    if ($stmtVoluntariados) {
        if ($status !== null) {
            $stmtVoluntariados->bind_param("is", $instituicao_id, $status);
        } else {
            $stmtVoluntariados->bind_param("i", $instituicao_id);
        }
        
        $stmtVoluntariados->execute();
        $resultVoluntariados = $stmtVoluntariados->get_result();
        
        while ($row = $resultVoluntariados->fetch_assoc()) {
            $row['tipo_conteudo'] = 'voluntariado';
            $voluntariados[] = $row;
        }
        
        $stmtVoluntariados->close();
    }
}

// ============================================
// BUSCAR PROJETOS
// ============================================

$projetos = [];

if ($tipo === null || $tipo === 'projeto') {
    $sqlProjetos = "SELECT 
        id,
        nome,
        descricao,
        localizacao,
        tipo,
        data_inicio,
        data_fim,
        responsavel,
        organizacao,
        status,
        mensagem_admin,
        data_criacao
    FROM projetos 
    WHERE instituicao_id = ? 
    AND deleted_at IS NULL";
    
    if ($status !== null) {
        $sqlProjetos .= " AND status = ?";
    }
    
    $sqlProjetos .= " ORDER BY data_criacao DESC";
    
    $stmtProjetos = $conn->prepare($sqlProjetos);
    
    if ($stmtProjetos) {
        if ($status !== null) {
            $stmtProjetos->bind_param("is", $instituicao_id, $status);
        } else {
            $stmtProjetos->bind_param("i", $instituicao_id);
        }
        
        $stmtProjetos->execute();
        $resultProjetos = $stmtProjetos->get_result();
        
        while ($row = $resultProjetos->fetch_assoc()) {
            $row['tipo_conteudo'] = 'projeto';
            $projetos[] = $row;
        }
        
        $stmtProjetos->close();
    }
}

// ============================================
// BUSCAR DONATIVOS
// ============================================

$donativos = [];

if ($tipo === null || $tipo === 'donativo') {
    $sqlDonativos = "SELECT
        id,
        nome,
        descricao,
        localizacao,
        tipo,
        categoria,
        status,
        mensagem_admin,
        criado_em as data_criacao
    FROM donativos
    WHERE instituicao_id = ?
    AND (deleted_at IS NULL)";

    if ($status !== null) {
        $sqlDonativos .= " AND status = ?";
    }

    $sqlDonativos .= " ORDER BY criado_em DESC";

    $stmtDonativos = $conn->prepare($sqlDonativos);

    if ($stmtDonativos) {
        if ($status !== null) {
            $stmtDonativos->bind_param("is", $instituicao_id, $status);
        } else {
            $stmtDonativos->bind_param("i", $instituicao_id);
        }

        $stmtDonativos->execute();
        $resultDonativos = $stmtDonativos->get_result();

        while ($row = $resultDonativos->fetch_assoc()) {
            $row['tipo_conteudo'] = 'donativo';
            $donativos[] = $row;
        }

        $stmtDonativos->close();
    }
}

// ============================================
// COMBINAR E ORDENAR RESULTADOS
// ============================================

$todosConteudos = array_merge($eventos, $voluntariados, $projetos, $donativos);

// Ordenar por data de criação (mais recentes primeiro)
usort($todosConteudos, function($a, $b) {
    return strtotime($b['data_criacao']) - strtotime($a['data_criacao']);
});

// ============================================
// ESTATÍSTICAS
// ============================================

$estatisticas = [
    'total' => count($todosConteudos),
    'eventos' => count($eventos),
    'voluntariados' => count($voluntariados),
    'projetos' => count($projetos),
    'donativos' => count($donativos),
    'por_status' => [
        'pendente' => 0,
        'aprovado' => 0,
        'rejeitado' => 0
    ]
];

foreach ($todosConteudos as $conteudo) {
    if (isset($conteudo['status'])) {
        $estatisticas['por_status'][$conteudo['status']]++;
    }
}

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'instituicao' => [
        'id' => $instituicao['id'],
        'nome' => $instituicao['nome']
    ],
    'estatisticas' => $estatisticas,
    'conteudos' => $todosConteudos
], 200);

?>