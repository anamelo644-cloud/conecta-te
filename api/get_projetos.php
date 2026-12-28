<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Projetos
 * ========================================
 * Endpoint: get_projetos.php
 * Método: GET
 * Descrição: Lista projetos sociais disponíveis no Porto
 * 
 * NOTA: Este endpoint assume que existe uma tabela 'projetos'
 * Se a tabela não existir, será necessário criá-la primeiro
 */

require_once 'api_config.php';

requireGet();

// ============================================
// 1. VERIFICAR SE TABELA PROJETOS EXISTE
// ============================================

// Verificar se a tabela existe na base de dados
$sqlCheckTable = "SHOW TABLES LIKE 'projetos'";
$resultCheck = $conn->query($sqlCheckTable);

if ($resultCheck->num_rows === 0) {
    // Tabela não existe - informar o utilizador
    sendError(
        "A tabela 'projetos' ainda não existe na base de dados. Por favor, crie a tabela primeiro.", 
        501, // 501 Not Implemented
        [
            'sugestao' => 'Execute o SQL de criação da tabela projetos',
            'sql_exemplo' => 'CREATE TABLE projetos (id INT PRIMARY KEY AUTO_INCREMENT, nome VARCHAR(100), descricao TEXT, localizacao VARCHAR(200), tipo VARCHAR(50), data_inicio DATE, responsavel VARCHAR(100))'
        ]
    );
}

// ============================================
// 2. OBTER E VALIDAR PARÂMETROS
// ============================================

// Filtro por tipo de utilizador (beneficiario/ajudante/hibrido)
$tipo_utilizador = isset($_GET['tipo_utilizador']) ? sanitize($_GET['tipo_utilizador']) : null;

// Filtros opcionais
$tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
$localizacao = isset($_GET['localizacao']) ? sanitize($_GET['localizacao']) : null;
$search = isset($_GET['search']) ? sanitize($_GET['search']) : null;

// Paginação
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
$offset = ($page - 1) * $limit;

// Ordenação (por padrão ordena por data de início mais recente)
$orderBy = isset($_GET['order_by']) ? sanitize($_GET['order_by']) : 'id';
$orderDirection = isset($_GET['order']) && strtoupper($_GET['order']) === 'DESC' ? 'DESC' : 'ASC';

// Campos permitidos para ordenação (segurança contra SQL injection)
$allowedOrderFields = ['id', 'nome', 'data_inicio', 'tipo', 'localizacao'];
if (!in_array($orderBy, $allowedOrderFields)) {
    $orderBy = 'id';
}

// ============================================
// 3. CONSTRUIR QUERY COM FILTROS
// ============================================

$whereConditions = ["1=1"];
$params = [];
$types = "";

// Só mostrar projetos aprovados ou criados pelo admin
$whereConditions[] = "(status IS NULL OR status = '' OR status = 'aprovado')";

// Excluir projetos suspensos ou cancelados
$whereConditions[] = "(estado IS NULL OR estado = '' OR estado = 'ativo')";

// Excluir projetos cuja data_fim já passou
$whereConditions[] = "(data_fim IS NULL OR data_fim >= CURDATE())";

// Aplicar filtro de tipo se fornecido
if ($tipo !== null) {
    $whereConditions[] = "tipo = ?";
    $params[] = $tipo;
    $types .= "s";
}

// Aplicar filtro de localização se fornecido
if ($localizacao !== null) {
    $whereConditions[] = "localizacao LIKE ?";
    $params[] = "%{$localizacao}%";
    $types .= "s";
}

// Aplicar busca por nome ou descrição se fornecida
if ($search !== null) {
    $whereConditions[] = "(nome LIKE ? OR descricao LIKE ?)";
    $params[] = "%{$search}%";
    $params[] = "%{$search}%";
    $types .= "ss";
}

// Filtrar por destinatario com base no tipo de utilizador
// NULL ou 'todos' = visível a todos; plural 'ajudantes'/'beneficiarios' também aceite
if ($tipo_utilizador === 'beneficiario') {
    $whereConditions[] = "(destinatario IN ('beneficiario', 'beneficiarios', 'todos') OR destinatario IS NULL OR destinatario = '')";
} elseif ($tipo_utilizador === 'ajudante') {
    $whereConditions[] = "(destinatario IN ('ajudante', 'ajudantes', 'todos') OR destinatario IS NULL OR destinatario = '')";
}
// hibrido ou null = mostra tudo

$whereClause = implode(" AND ", $whereConditions);

// ============================================
// 4. BUSCAR PROJETOS E TOTAL (1 QUERY)
// ============================================

// Query otimizada que busca dados e conta total numa só execução
$sql = "SELECT
            *,
            IFNULL((SELECT nome FROM instituicoes WHERE id = instituicao_id), 'Administração') as publicado_por,
            (SELECT COUNT(*) FROM projetos WHERE {$whereClause}) as total_registos
        FROM projetos
        WHERE {$whereClause}
        ORDER BY {$orderBy} {$orderDirection}
        LIMIT ? OFFSET ?";

// Duplicar parâmetros (para a subquery de contagem e para a query principal)
$allParams = array_merge($params, $params);
$allTypes = $types . $types . "ii";
$allParams[] = $limit;
$allParams[] = $offset;

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar query de projetos", ['error' => $conn->error]);
    sendError("Erro ao buscar projetos", 500);
}

// Fazer bind dos parâmetros apenas se existirem
if (!empty($allParams)) {
    $stmt->bind_param($allTypes, ...$allParams);
}

$stmt->execute();
$result = $stmt->get_result();

// ============================================
// 5. PROCESSAR RESULTADOS
// ============================================

$projetos = [];
$totalProjetos = 0;

while ($row = $result->fetch_assoc()) {
    // Capturar o total apenas uma vez
    if ($totalProjetos === 0) {
        $totalProjetos = (int)$row['total_registos'];
    }
    
    // Remover o campo auxiliar total_registos antes de enviar ao cliente
    unset($row['total_registos']);
    
    // Formatar datas se existirem
    if (isset($row['data_inicio']) && $row['data_inicio']) {
        $row['data_inicio_formatada'] = date('d/m/Y', strtotime($row['data_inicio']));
    }
    
    if (isset($row['data_fim']) && $row['data_fim']) {
        $row['data_fim_formatada'] = date('d/m/Y', strtotime($row['data_fim']));
    }
    
    // Converter IDs para inteiros
    if (isset($row['id'])) {
        $row['id'] = (int)$row['id'];
    }
    
    $projetos[] = $row;
}

$stmt->close();

// ============================================
// 6. CALCULAR METADADOS DE PAGINAÇÃO
// ============================================

$totalPages = $totalProjetos > 0 ? ceil($totalProjetos / $limit) : 0;

$pagination = [
    'current_page' => $page,
    'per_page' => $limit,
    'total_items' => $totalProjetos,
    'total_pages' => $totalPages,
    'has_next_page' => $page < $totalPages,
    'has_previous_page' => $page > 1
];

// ============================================
// 7. ESTATÍSTICAS ADICIONAIS
// ============================================

$estatisticas = [
    'total_resultados' => count($projetos),
    'filtros_aplicados' => [
        'tipo' => $tipo,
        'localizacao' => $localizacao,
        'search' => $search
    ]
];

// ============================================
// 8. ENVIAR RESPOSTA
// ============================================

// Se não houver projetos, informar com mensagem apropriada
if (empty($projetos)) {
    sendSuccess(
        [
            'projetos' => [],
            'pagination' => $pagination,
            'estatisticas' => $estatisticas
        ],
        "Nenhum projeto encontrado com os filtros aplicados",
        200
    );
}

// Enviar lista de projetos com sucesso
sendSuccess(
    [
        'projetos' => $projetos,
        'pagination' => $pagination,
        'estatisticas' => $estatisticas
    ],
    "Projetos carregados com sucesso",
    200
);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>