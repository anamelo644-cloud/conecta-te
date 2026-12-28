<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Voluntariados
 * ========================================
 * Endpoint: get_voluntariados.php
 * Método: GET
 * Descrição: Lista oportunidades de voluntariado disponíveis no Porto
 * 
 * NOTA: Este endpoint assume que existe uma tabela 'voluntariados'
 * Se a tabela não existir, será necessário criá-la primeiro
 */

require_once 'api_config.php';

requireGet();

// ============================================
// 1. VERIFICAR SE TABELA VOLUNTARIADOS EXISTE
// ============================================

// Verificar se a tabela existe na base de dados
$sqlCheckTable = "SHOW TABLES LIKE 'voluntariados'";
$resultCheck = $conn->query($sqlCheckTable);

if ($resultCheck->num_rows === 0) {
    // Tabela não existe - informar o utilizador
    sendError(
        "A tabela 'voluntariados' ainda não existe na base de dados. Por favor, crie a tabela primeiro.", 
        501, // 501 Not Implemented
        [
            'sugestao' => 'Execute o SQL de criação da tabela voluntariados',
            'sql_exemplo' => 'CREATE TABLE voluntariados (id INT PRIMARY KEY AUTO_INCREMENT, nome VARCHAR(100), descricao TEXT, localizacao VARCHAR(200), tipo VARCHAR(50), data_inicio DATE, data_fim DATE, vagas_disponiveis INT, responsavel VARCHAR(100))'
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
$categoria = isset($_GET['categoria']) ? sanitize($_GET['categoria']) : null;
$localizacao = isset($_GET['localizacao']) ? sanitize($_GET['localizacao']) : null;
$search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
$data_inicio = isset($_GET['data_inicio']) ? sanitize($_GET['data_inicio']) : null;
$data_fim = isset($_GET['data_fim']) ? sanitize($_GET['data_fim']) : null;

// Filtros específicos de voluntariado
$apenas_com_vagas = isset($_GET['apenas_com_vagas']) && $_GET['apenas_com_vagas'] === 'true';
$apenas_ativos = isset($_GET['apenas_ativos']) && $_GET['apenas_ativos'] === 'true';

// Paginação
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
$offset = ($page - 1) * $limit;

// Ordenação (por padrão ordena por data de início mais recente)
$orderBy = isset($_GET['order_by']) ? sanitize($_GET['order_by']) : 'data_inicio';
$orderDirection = isset($_GET['order']) && strtoupper($_GET['order']) === 'DESC' ? 'DESC' : 'ASC';

// Campos permitidos para ordenação (segurança contra SQL injection)
$allowedOrderFields = ['id', 'nome', 'data_inicio', 'data_fim', 'tipo', 'localizacao', 'vagas_disponiveis'];
if (!in_array($orderBy, $allowedOrderFields)) {
    $orderBy = 'data_inicio';
}

// ============================================
// 3. VALIDAR DATAS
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
// 4. CONSTRUIR QUERY COM FILTROS
// ============================================

$whereConditions = ["1=1"];
$params = [];
$types = "";

// Só mostrar voluntariados aprovados ou criados pelo admin
$whereConditions[] = "(status IS NULL OR status = '' OR status = 'aprovado')";

// Excluir voluntariados cuja data_fim já passou
$whereConditions[] = "(data_fim IS NULL OR data_fim >= CURDATE())";

// Aplicar filtro de tipo se fornecido
if ($tipo !== null) {
    $whereConditions[] = "tipo = ?";
    $params[] = $tipo;
    $types .= "s";
}

// Aplicar filtro de categoria se fornecido
if ($categoria !== null) {
    $whereConditions[] = "categoria = ?";
    $params[] = $categoria;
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

// Aplicar filtro de data de início
if ($data_inicio !== null) {
    $whereConditions[] = "data_inicio >= ?";
    $params[] = $data_inicio;
    $types .= "s";
}

// Aplicar filtro de data de fim
if ($data_fim !== null) {
    $whereConditions[] = "data_fim <= ?";
    $params[] = $data_fim;
    $types .= "s";
}

// Filtrar apenas voluntariados com vagas disponíveis
if ($apenas_com_vagas) {
    $whereConditions[] = "vagas_disponiveis > 0";
}

// Filtrar por público-alvo com base no tipo de utilizador
// NULL ou 'todos' = visível a todos; plural 'ajudantes'/'beneficiarios' também aceite
if ($tipo_utilizador === 'beneficiario') {
    $whereConditions[] = "(publico_alvo IN ('beneficiario', 'beneficiarios', 'todos') OR publico_alvo IS NULL OR publico_alvo = '')";
} elseif ($tipo_utilizador === 'ajudante') {
    $whereConditions[] = "(publico_alvo IN ('ajudante', 'ajudantes', 'todos') OR publico_alvo IS NULL OR publico_alvo = '')";
}
// hibrido ou null = mostra tudo

// Filtrar apenas voluntariados ativos (que ainda não terminaram)
if ($apenas_ativos) {
    $whereConditions[] = "estado = 'ativo'";
    $whereConditions[] = "(data_fim IS NULL OR data_fim >= CURDATE())";
}

$whereClause = implode(" AND ", $whereConditions);

// ============================================
// 5. BUSCAR VOLUNTARIADOS E TOTAL (1 QUERY)
// ============================================

// Query otimizada que busca dados e conta total numa só execução
$sql = "SELECT
            *,
            IFNULL((SELECT nome FROM instituicoes WHERE id = instituicao_id), 'Administração') as publicado_por,
            (SELECT COUNT(*) FROM voluntariados WHERE {$whereClause}) as total_registos
        FROM voluntariados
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
    logError("Erro ao preparar query de voluntariados", ['error' => $conn->error]);
    sendError("Erro ao buscar voluntariados", 500);
}

// Fazer bind dos parâmetros apenas se existirem
if (!empty($allParams)) {
    $stmt->bind_param($allTypes, ...$allParams);
}

$stmt->execute();
$result = $stmt->get_result();

// ============================================
// 6. PROCESSAR RESULTADOS
// ============================================

$voluntariados = [];
$totalVoluntariados = 0;

while ($row = $result->fetch_assoc()) {
    // Capturar o total apenas uma vez
    if ($totalVoluntariados === 0) {
        $totalVoluntariados = (int)$row['total_registos'];
    }
    
    // Remover o campo auxiliar total_registos antes de enviar ao cliente
    unset($row['total_registos']);
    
    // Converter ID para inteiro
    if (isset($row['id'])) {
        $row['id'] = (int)$row['id'];
    }
    
    // Converter vagas disponíveis para inteiro
    if (isset($row['vagas_disponiveis'])) {
        $row['vagas_disponiveis'] = (int)$row['vagas_disponiveis'];
    }
    
    // Formatar datas e calcular status
    if (isset($row['data_inicio']) && $row['data_inicio']) {
        $dataInicio = strtotime($row['data_inicio']);
        $row['data_inicio_formatada'] = date('d/m/Y', $dataInicio);
        
        // Calcular dias até início
        $hoje = strtotime('today');
        $diasAteInicio = floor(($dataInicio - $hoje) / 86400);
        
        if ($diasAteInicio < 0) {
            $row['status_inicio'] = 'em_andamento';
        } else {
            $row['status_inicio'] = 'proximamente';
            $row['dias_ate_inicio'] = (int)$diasAteInicio;
        }
    }
    
    if (isset($row['data_fim']) && $row['data_fim']) {
        $dataFim = strtotime($row['data_fim']);
        $row['data_fim_formatada'] = date('d/m/Y', $dataFim);
        
        // Verificar se já terminou
        $hoje = strtotime('today');
        if ($dataFim < $hoje) {
            $row['voluntariado_terminou'] = true;
        } else {
            $row['voluntariado_terminou'] = false;
        }
    } else {
        $row['voluntariado_terminou'] = false;
    }
    
    // Determinar disponibilidade
    $row['disponivel'] = !$row['voluntariado_terminou'] && 
                         (!isset($row['vagas_disponiveis']) || $row['vagas_disponiveis'] > 0);
    
    $voluntariados[] = $row;
}

$stmt->close();

// ============================================
// 7. CALCULAR METADADOS DE PAGINAÇÃO
// ============================================

$totalPages = $totalVoluntariados > 0 ? ceil($totalVoluntariados / $limit) : 0;

$pagination = [
    'current_page' => $page,
    'per_page' => $limit,
    'total_items' => $totalVoluntariados,
    'total_pages' => $totalPages,
    'has_next_page' => $page < $totalPages,
    'has_previous_page' => $page > 1
];

// ============================================
// 8. ESTATÍSTICAS ADICIONAIS
// ============================================

$estatisticas = [
    'total_resultados' => count($voluntariados),
    'filtros_aplicados' => [
        'tipo' => $tipo,
        'localizacao' => $localizacao,
        'search' => $search,
        'data_inicio' => $data_inicio,
        'data_fim' => $data_fim,
        'apenas_com_vagas' => $apenas_com_vagas,
        'apenas_ativos' => $apenas_ativos
    ]
];

// ============================================
// 9. ENVIAR RESPOSTA
// ============================================

// Se não houver voluntariados, informar com mensagem apropriada
if (empty($voluntariados)) {
    sendSuccess(
        [
            'voluntariados' => [],
            'pagination' => $pagination,
            'estatisticas' => $estatisticas
        ],
        "Nenhum voluntariado encontrado com os filtros aplicados",
        200
    );
}

// Enviar lista de voluntariados com sucesso
sendSuccess(
    [
        'voluntariados' => $voluntariados,
        'pagination' => $pagination,
        'estatisticas' => $estatisticas
    ],
    "Voluntariados carregados com sucesso",
    200
);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>