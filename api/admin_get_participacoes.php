<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Todas Participações (Admin)
 * ========================================
 * Endpoint: admin_get_participacoes.php
 * Método: GET
 * Descrição: Admin pode ver todas as participações submetidas
 */

if (session_status() === PHP_SESSION_NONE) { session_start(); }
require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

requireGet();

// ============================================
// VALIDAR SESSÃO DE ADMIN
// ============================================
if (!isset($_SESSION['admin_id']) || empty($_SESSION['admin_id'])) {
    sendError("Sessão não autenticada. Faça login no painel admin.", 401);
}

// ============================================
// VALIDAR PARÂMETROS
// ============================================

// Filtro opcional por status (pendente, aprovada, rejeitada, todas)
$status_filter = isset($_GET['status']) ? sanitize($_GET['status']) : 'todas';

// Validar status
$valid_statuses = ['pendente', 'aprovada', 'rejeitada', 'todas'];
if (!in_array($status_filter, $valid_statuses)) {
    sendError("Status inválido", 400);
}

// Paginação
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 50;
$offset = ($page - 1) * $limit;

// ============================================
// CONSTRUIR QUERY
// ============================================

$whereClause = "1=1";
$params = [];
$types = "";

if ($status_filter !== 'todas') {
    $whereClause .= " AND p.estado = ?";
    $params[] = $status_filter;
    $types .= "s";
}

// Excluir participações de atividades geridas por instituições (são geridas pelas próprias)
$whereClause .= " AND c.instituicao_id IS NULL";

// ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
$sqlCount = "SELECT COUNT(*) as total
             FROM participacoes p
             LEFT JOIN (
                 SELECT id, instituicao_id, 'voluntariado' AS src FROM voluntariados
                 UNION ALL
                 SELECT id, instituicao_id, 'projeto' AS src FROM projetos
             ) c ON c.id = p.id_atividade AND c.src = p.tipo
             WHERE {$whereClause}";

$stmtCount = $conn->prepare($sqlCount);

if ($status_filter !== 'todas') {
    $stmtCount->bind_param($types, ...$params);
}

$stmtCount->execute();
$resultCount = $stmtCount->get_result();
$totalParticipacoes = (int)$resultCount->fetch_assoc()['total'];
$stmtCount->close();

// ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
$sqlParticipacoes = "SELECT 
                        p.id,
                        p.id_utilizador,
                        p.tipo,
                        p.id_atividade,
                        p.nome_atividade,
                        p.data_participacao,
                        DATE_FORMAT(p.data_participacao, '%d/%m/%Y') as data_participacao_formatada,
                        p.descricao_atividade,
                        p.foto_comprovativo,
                        p.pontos_atribuir,
                        p.estado,
                        p.data_submissao,
                        DATE_FORMAT(p.data_submissao, '%d/%m/%Y %H:%i') as data_submissao_formatada,
                        p.data_validacao,
                        DATE_FORMAT(p.data_validacao, '%d/%m/%Y %H:%i') as data_validacao_formatada,
                        p.observacoes_admin,
                        u.nome as utilizador_nome,
                        u.email as utilizador_email,
                        u.pontos as utilizador_pontos_totais
                     FROM participacoes p
                     INNER JOIN utilizadores u ON p.id_utilizador = u.id
                     LEFT JOIN (
                         SELECT id, instituicao_id, 'voluntariado' AS src FROM voluntariados
                         UNION ALL
                         SELECT id, instituicao_id, 'projeto' AS src FROM projetos
                     ) c ON c.id = p.id_atividade AND c.src = p.tipo
                     WHERE {$whereClause}
                     ORDER BY p.data_submissao DESC
                     LIMIT ? OFFSET ?";

$stmtParticipacoes = $conn->prepare($sqlParticipacoes);

$paramsWithPagination = array_merge($params, [$limit, $offset]);
$typesWithPagination = $types . "ii";

$stmtParticipacoes->bind_param($typesWithPagination, ...$paramsWithPagination);
$stmtParticipacoes->execute();
$resultParticipacoes = $stmtParticipacoes->get_result();

$participacoes = [];

while ($part = $resultParticipacoes->fetch_assoc()) {
    // Construir URL da foto
if (!empty($part['foto_comprovativo'])) {
    // Remover barra inicial se existir
    $foto = ltrim($part['foto_comprovativo'], '/');
    
    // Se NÃO contém "uploads/", adicionar o caminho completo
    if (strpos($foto, 'uploads/') === false) {
        $foto = 'uploads/participacoes/' . $foto;
    }
    
    $fotoUrl = $baseApiUrl . '/' . $foto;
} else {
    $fotoUrl = null;
}
    
    // Badge para facilitar no frontend
    $statusBadge = '';
    $statusTexto = '';
    switch ($part['estado']) {
        case 'pendente':
            $statusBadge = 'warning';
            $statusTexto = 'Pendente';
            break;
        case 'aprovada':
            $statusBadge = 'success';
            $statusTexto = 'Aprovada';
            break;
        case 'rejeitada':
            $statusBadge = 'danger';
            $statusTexto = 'Rejeitada';
            break;
    }
    
    $tipoBadge = $part['tipo'] === 'voluntariado' ? 'primary' : 'info';
    $tipoTexto = $part['tipo'] === 'voluntariado' ? 'Voluntariado' : 'Projeto Social';
    
    $participacoes[] = [
        'id' => (int)$part['id'],
        'id_utilizador' => (int)$part['id_utilizador'],
        'tipo' => $part['tipo'],
        'tipo_badge' => $tipoBadge,
        'tipo_texto' => $tipoTexto,
        'id_atividade' => (int)$part['id_atividade'],
        'nome_atividade' => $part['nome_atividade'],
        'data_participacao' => $part['data_participacao'],
        'data_participacao_formatada' => $part['data_participacao_formatada'],
        'descricao_atividade' => $part['descricao_atividade'],
        'foto_comprovativo' => $part['foto_comprovativo'],
        'foto_url' => $fotoUrl,
        'pontos_atribuir' => (int)$part['pontos_atribuir'],
        'estado' => $part['estado'],
        'status_badge' => $statusBadge,
        'status_texto' => $statusTexto,
        'data_submissao' => $part['data_submissao'],
        'data_submissao_formatada' => $part['data_submissao_formatada'],
        'data_validacao' => $part['data_validacao'],
        'data_validacao_formatada' => $part['data_validacao_formatada'],
        'observacoes_admin' => $part['observacoes_admin'],
        'utilizador_nome' => $part['utilizador_nome'],
        'utilizador_email' => $part['utilizador_email'],
        'utilizador_pontos_totais' => (int)$part['utilizador_pontos_totais'],
        'instituicao_id' => $part['instituicao_id'] ? (int)$part['instituicao_id'] : null,
        'pendente_ha_dias' => $part['estado'] === 'pendente'
            ? (int)floor((time() - strtotime($part['data_submissao'])) / 86400)
            : 0,
    ];
}

$stmtParticipacoes->close();

// ============================================
// ESTATÍSTICAS GERAIS
// ============================================

// ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
// Estatísticas apenas de participações admin (excluir as de instituições)
$sqlStats = "SELECT
                COUNT(*) as total,
                SUM(CASE WHEN p.estado = 'pendente' THEN 1 ELSE 0 END) as pendentes,
                SUM(CASE WHEN p.estado = 'aprovada' THEN 1 ELSE 0 END) as aprovadas,
                SUM(CASE WHEN p.estado = 'rejeitada' THEN 1 ELSE 0 END) as rejeitadas,
                SUM(CASE WHEN p.estado = 'aprovada' THEN p.pontos_atribuir ELSE 0 END) as total_pontos_atribuidos
             FROM participacoes p
             LEFT JOIN (
                 SELECT id, instituicao_id, 'voluntariado' AS src FROM voluntariados
                 UNION ALL
                 SELECT id, instituicao_id, 'projeto' AS src FROM projetos
             ) c ON c.id = p.id_atividade AND c.src = p.tipo
             WHERE c.instituicao_id IS NULL";

$resultStats = $conn->query($sqlStats);
$estatisticas = $resultStats->fetch_assoc();

// ============================================
// PAGINAÇÃO
// ============================================

$totalPages = $totalParticipacoes > 0 ? ceil($totalParticipacoes / $limit) : 0;

// ============================================
// RESPOSTA
// ============================================

sendSuccess(
    [
        'participacoes' => $participacoes,
        'total_resultados' => count($participacoes),
        'filtro_aplicado' => $status_filter,
        'pagination' => [
            'current_page' => $page,
            'per_page' => $limit,
            'total_items' => $totalParticipacoes,
            'total_pages' => $totalPages,
        ],
        'estatisticas_gerais' => [
            'total' => (int)$estatisticas['total'],
            'pendentes' => (int)$estatisticas['pendentes'],
            'aprovadas' => (int)$estatisticas['aprovadas'],
            'rejeitadas' => (int)$estatisticas['rejeitadas'],
            'total_pontos_atribuidos' => (int)$estatisticas['total_pontos_atribuidos']
        ]
    ],
    "Participações carregadas com sucesso",
    200
);

?>