<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Eventos
 * ========================================
 * Endpoint: get_eventos.php
 * Método: GET
 * Descrição: Lista eventos com filtros e paginação
 */

require_once 'api_config.php';

requireGet();

// ============================================
// 1. OBTER E VALIDAR PARÂMETROS
// ============================================

$tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
$id_categoria = isset($_GET['id_categoria']) ? (int)$_GET['id_categoria'] : null;
$localizacao = isset($_GET['localizacao']) ? sanitize($_GET['localizacao']) : null;
$data_inicio = isset($_GET['data_inicio']) ? sanitize($_GET['data_inicio']) : null;
$data_fim = isset($_GET['data_fim']) ? sanitize($_GET['data_fim']) : null;
$search = isset($_GET['search']) ? sanitize($_GET['search']) : null;

$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
$offset = ($page - 1) * $limit;

$orderBy = isset($_GET['order_by']) ? sanitize($_GET['order_by']) : 'data';
$orderDirection = isset($_GET['order']) && strtoupper($_GET['order']) === 'DESC' ? 'DESC' : 'ASC';

$allowedOrderFields = ['id', 'nome', 'data', 'localizacao', 'tipo'];
if (!in_array($orderBy, $allowedOrderFields)) {
    $orderBy = 'data';
}

// ============================================
// 2. VALIDAR DATAS
// ============================================

if ($data_inicio !== null && !preg_match('/^\d{4}-\d{2}-\d{2}$/', $data_inicio)) {
    sendError("Formato de data_inicio inválido. Use YYYY-MM-DD", 400);
}

if ($data_fim !== null && !preg_match('/^\d{4}-\d{2}-\d{2}$/', $data_fim)) {
    sendError("Formato de data_fim inválido. Use YYYY-MM-DD", 400);
}

if ($data_inicio !== null && $data_fim !== null && $data_inicio > $data_fim) {
    sendError("A data_inicio não pode ser posterior à data_fim", 400);
}

// ============================================
// 3. CONSTRUIR WHERE CLAUSE
// ============================================

$whereConditions = ["1=1"];
$params = [];
$types = "";

// Só mostrar eventos aprovados ou criados pelo admin
$whereConditions[] = "(e.status IS NULL OR e.status = '' OR e.status = 'aprovado')";

// Excluir eventos cuja data já passou
$whereConditions[] = "e.data >= CURDATE()";

if ($tipo !== null) {
    $whereConditions[] = "e.tipo = ?";
    $params[] = $tipo;
    $types .= "s";
}

if ($id_categoria !== null) {
    $whereConditions[] = "e.id_categoria = ?";
    $params[] = $id_categoria;
    $types .= "i";
}

if ($localizacao !== null) {
    $whereConditions[] = "e.localizacao LIKE ?";
    $params[] = "%{$localizacao}%";
    $types .= "s";
}

if ($data_inicio !== null) {
    $whereConditions[] = "e.data >= ?";
    $params[] = $data_inicio;
    $types .= "s";
}

if ($data_fim !== null) {
    $whereConditions[] = "e.data <= ?";
    $params[] = $data_fim;
    $types .= "s";
}

if ($search !== null) {
    $whereConditions[] = "(e.nome LIKE ? OR e.descricao LIKE ?)";
    $params[] = "%{$search}%";
    $params[] = "%{$search}%";
    $types .= "ss";
}

$whereClause = implode(" AND ", $whereConditions);

// ============================================
// 4. CONTAR TOTAL DE REGISTOS
// ============================================

$sqlCount = "SELECT COUNT(*) as total FROM eventos e WHERE {$whereClause}";
$stmtCount = $conn->prepare($sqlCount);

if (!$stmtCount) {
    logError("Erro ao preparar query de contagem", ['error' => $conn->error]);
    sendError("Erro ao buscar eventos", 500);
}

if (!empty($params)) {
    $stmtCount->bind_param($types, ...$params);
}

$stmtCount->execute();
$resultCount = $stmtCount->get_result();
$totalEventos = $resultCount->fetch_assoc()['total'];
$stmtCount->close();

// ============================================
// 5. BUSCAR EVENTOS (SEM JOIN DE PARTICIPAÇÕES)
// ============================================

$sql = "SELECT
            e.id,
            e.nome,
            e.descricao,
            e.localizacao,
            e.tipo,
            e.data,
            e.hora,
            e.site_inscricao,
            e.evento_pago,
            e.preco,
            e.imagem_url,
            e.responsavel,
            e.organizacao,
            e.contacto_email,
            e.contacto_telefone,
            e.id_categoria,
            c.nome as categoria_nome,
            IFNULL((SELECT i.nome FROM instituicoes i WHERE i.id = e.instituicao_id), 'Administração') as publicado_por
        FROM eventos e
        LEFT JOIN categorias c ON e.id_categoria = c.id
        WHERE {$whereClause}
        ORDER BY e.{$orderBy} {$orderDirection}
        LIMIT ? OFFSET ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar query de eventos", ['error' => $conn->error]);
    sendError("Erro ao buscar eventos", 500);
}

$allParams = $params;
$allTypes = $types . "ii";
$allParams[] = $limit;
$allParams[] = $offset;

if (!empty($allParams)) {
    $stmt->bind_param($allTypes, ...$allParams);
}

$stmt->execute();
$result = $stmt->get_result();

// ============================================
// 6. PROCESSAR RESULTADOS
// ============================================

$eventos = [];

while ($row = $result->fetch_assoc()) {
    $dataFormatada = null;
    $dias_ate_evento = null;
    $evento_passou = false;
    
    if ($row['data']) {
        $dataEvento = strtotime($row['data']);
        $dataFormatada = date('d/m/Y', $dataEvento);
        
        $hoje = strtotime('today');
        $diferencaDias = floor(($dataEvento - $hoje) / 86400);
        
        if ($diferencaDias < 0) {
            $evento_passou = true;
        } else {
            $dias_ate_evento = (int)$diferencaDias;
        }
    }
    
    $eventos[] = [
        'id' => (int)$row['id'],
        'nome' => $row['nome'],
        'descricao' => $row['descricao'],
        'localizacao' => $row['localizacao'],
        'tipo' => $row['tipo'],
        'data' => $row['data'],
        'data_formatada' => $dataFormatada,
        'hora' => $row['hora'],
        'site_inscricao' => $row['site_inscricao'],
        'evento_pago' => (int)$row['evento_pago'],
        'preco' => $row['preco'] ? (float)$row['preco'] : null,
        'imagem_url' => $row['imagem_url'],
        'responsavel' => $row['responsavel'] ?? null,
        'organizacao' => $row['organizacao'] ?? null,
        'contacto_email' => $row['contacto_email'] ?? null,
        'contacto_telefone' => $row['contacto_telefone'] ?? null,
        'dias_ate_evento' => $dias_ate_evento,
        'evento_passou' => $evento_passou,
        'id_categoria' => $row['id_categoria'] ? (int)$row['id_categoria'] : null,
        'categoria_nome' => $row['categoria_nome'],
        'total_participantes' => 0,
        'publicado_por' => $row['publicado_por']
    ];
}

$stmt->close();

// ============================================
// 7. CALCULAR PAGINAÇÃO
// ============================================

$totalPages = $totalEventos > 0 ? ceil($totalEventos / $limit) : 0;

$pagination = [
    'current_page' => $page,
    'per_page' => $limit,
    'total_items' => $totalEventos,
    'total_pages' => $totalPages,
    'has_next_page' => $page < $totalPages,
    'has_previous_page' => $page > 1
];

// ============================================
// 8. ESTATÍSTICAS ADICIONAIS
// ============================================

$estatisticas = [
    'total_resultados' => count($eventos),
    'filtros_aplicados' => [
        'tipo' => $tipo,
        'categoria' => $id_categoria,
        'localizacao' => $localizacao,
        'data_inicio' => $data_inicio,
        'data_fim' => $data_fim,
        'search' => $search
    ]
];

// ============================================
// 9. ENVIAR RESPOSTA
// ============================================

sendSuccess(
    [
        'eventos' => $eventos,
        'pagination' => $pagination,
        'estatisticas' => $estatisticas
    ],
    count($eventos) > 0 ? "Eventos carregados com sucesso" : "Nenhum evento encontrado com os filtros aplicados",
    200
);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>