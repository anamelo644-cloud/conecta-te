<?php
/**
 * ========================================
 * CONECTA-TE API - Buscar Minhas Participações
 * ========================================
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode([
        'success' => false,
        'message' => 'Método não permitido. Use GET.'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

try {
    // ========================================
    // AUTENTICAÇÃO POR TOKEN
    // ========================================
    $authUser = requireAuth($conn);
    $id_utilizador = (int)$authUser['id'];

    // ========================================
    // 2. PARÂMETROS DE PAGINAÇÃO E FILTRO
    // ========================================
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $estado_filtro = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;

    // ========================================
    // 3. CONSTRUIR QUERY COM FILTROS
    // ========================================
    $whereConditions = ["id_utilizador = ?"];
    $params = [$id_utilizador];
    $types = "i";

    if ($estado_filtro !== null && !empty($estado_filtro)) {
        $whereConditions[] = "estado = ?";
        $params[] = $estado_filtro;
        $types .= "s";
    }

    $whereClause = implode(" AND ", $whereConditions);

    // ========================================
    // 4. CONTAR TOTAL DE PARTICIPAÇÕES
    // ========================================
    $sqlCount = "SELECT COUNT(*) as total FROM participacoes WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);
    
    if (!$stmtCount) {
        throw new Exception("Erro ao preparar query de contagem: " . $conn->error);
    }
    
    $stmtCount->bind_param($types, ...$params);
    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $total_items = (int)$resultCount->fetch_assoc()['total'];
    $stmtCount->close();

    // ========================================
    // 5. BUSCAR PARTICIPAÇÕES
    // ========================================
    $sql = "SELECT 
                id,
                id_utilizador,
                tipo,
                id_atividade,
                nome_atividade,
                data_participacao,
                descricao_atividade,
                foto_comprovativo,
                estado,
                pontos_atribuir,
                data_submissao,
                data_validacao,
                id_admin_validador,
                observacoes_admin
            FROM participacoes
            WHERE {$whereClause}
            ORDER BY data_submissao DESC
            LIMIT ? OFFSET ?";

    $stmt = $conn->prepare($sql);
    
    if (!$stmt) {
        throw new Exception("Erro ao preparar query principal: " . $conn->error);
    }

    // Adicionar parâmetros de paginação
    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";

    $stmt->bind_param($types, ...$params);
    $stmt->execute();
    $result = $stmt->get_result();

    // ========================================
    // 6. PROCESSAR RESULTADOS
    // ========================================
    $participacoes = [];
    
    // base URL já definida em api_config.php como $baseApiUrl

    while ($row = $result->fetch_assoc()) {
        // Construir URL completa da foto
        $foto_url = null;
        if (!empty($row['foto_comprovativo'])) {
            $foto_url = "$baseApiUrl/uploads/participacoes/" . $row['foto_comprovativo'];
        }

        // Formatar datas
        $data_participacao_formatada = null;
        if (!empty($row['data_participacao'])) {
            $timestamp = strtotime($row['data_participacao']);
            $data_participacao_formatada = date('d/m/Y', $timestamp);
        }

        $data_submissao_formatada = null;
        if (!empty($row['data_submissao'])) {
            $timestamp = strtotime($row['data_submissao']);
            $data_submissao_formatada = date('d/m/Y H:i', $timestamp);
        }

        $data_validacao_formatada = null;
        if (!empty($row['data_validacao'])) {
            $timestamp = strtotime($row['data_validacao']);
            $data_validacao_formatada = date('d/m/Y H:i', $timestamp);
        }

        $participacoes[] = [
            'id' => (int)$row['id'],
            'id_utilizador' => (int)$row['id_utilizador'],
            'tipo' => $row['tipo'],
            'id_atividade' => (int)$row['id_atividade'],
            'nome_atividade' => $row['nome_atividade'],
            'data_participacao' => $row['data_participacao'],
            'data_participacao_formatada' => $data_participacao_formatada,
            'descricao_atividade' => $row['descricao_atividade'],
            'foto_comprovativo' => $row['foto_comprovativo'],
            'foto_url' => $foto_url,
            'estado' => $row['estado'],
            'pontos_atribuir' => (int)$row['pontos_atribuir'],
            'data_submissao' => $row['data_submissao'],
            'data_submissao_formatada' => $data_submissao_formatada,
            'data_validacao' => $row['data_validacao'],
            'data_validacao_formatada' => $data_validacao_formatada,
            'id_admin_validador' => $row['id_admin_validador'] ? (int)$row['id_admin_validador'] : null,
            'observacoes_admin' => $row['observacoes_admin']
        ];
    }

    $stmt->close();

    // ========================================
    // 7. CALCULAR ESTATÍSTICAS
    // ========================================
    $estatisticas = [
        'total' => 0,
        'pendentes' => 0,
        'aprovadas' => 0,
        'rejeitadas' => 0,
        'total_pontos_ganhos' => 0
    ];

    $sqlStats = "SELECT 
                    COUNT(*) as total,
                    SUM(CASE WHEN estado = 'pendente' THEN 1 ELSE 0 END) as pendentes,
                    SUM(CASE WHEN estado = 'aprovada' THEN 1 ELSE 0 END) as aprovadas,
                    SUM(CASE WHEN estado = 'rejeitada' THEN 1 ELSE 0 END) as rejeitadas,
                    SUM(CASE WHEN estado = 'aprovada' THEN pontos_atribuir ELSE 0 END) as total_pontos
                 FROM participacoes
                 WHERE id_utilizador = ?";

    $stmtStats = $conn->prepare($sqlStats);
    $stmtStats->bind_param("i", $id_utilizador);
    $stmtStats->execute();
    $resultStats = $stmtStats->get_result();
    $stats = $resultStats->fetch_assoc();
    $stmtStats->close();

    $estatisticas = [
        'total' => (int)$stats['total'],
        'pendentes' => (int)$stats['pendentes'],
        'aprovadas' => (int)$stats['aprovadas'],
        'rejeitadas' => (int)$stats['rejeitadas'],
        'total_pontos_ganhos' => (int)$stats['total_pontos']
    ];

    // ========================================
    // 8. PAGINAÇÃO
    // ========================================
    $total_pages = $total_items > 0 ? ceil($total_items / $limit) : 0;

    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => $total_items,
        'total_pages' => $total_pages,
        'has_next_page' => $page < $total_pages,
        'has_previous_page' => $page > 1
    ];

    // ========================================
    // 9. RETORNAR RESPOSTA
    // ========================================
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Participações carregadas com sucesso',
        'data' => [
            'participacoes' => $participacoes,
            'estatisticas' => $estatisticas,
            'pagination' => $pagination
        ]
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

} catch (Exception $e) {
    error_log("ERRO em get_minhas_participacoes.php: " . $e->getMessage());
    
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Erro ao carregar participações: ' . $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}

$conn->close();
?>