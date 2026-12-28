<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Eventos (Admin)
 * ========================================
 * Endpoint: admin_eventos.php
 * Métodos: GET, POST, PUT, DELETE
 */

require_once 'admin_config.php';
require_once __DIR__ . '/../notification_helper.php';

$method = getRequestMethod();

// ============================================
// GET - LISTAR EVENTOS
// ============================================

if ($method === 'GET') {
    $admin = validarAdmin($conn);
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $status = isset($_GET['status']) ? sanitize($_GET['status']) : null;
    
    $whereConditions = ["1=1"];
    $params = [];
    $types = "";
    
    if ($search !== null) {
        $whereConditions[] = "(e.nome LIKE ? OR e.descricao LIKE ? OR e.localizacao LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "sss";
    }

    if ($tipo !== null) {
        $whereConditions[] = "e.tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }

    if ($status === 'ativos') {
        $whereConditions[] = "e.data >= CURDATE()";
    } elseif ($status === 'passados') {
        $whereConditions[] = "e.data < CURDATE()";
    }

    // Admin vê todos os eventos (incluindo pendentes de instituições)
    // Exclui apenas os soft-deleted
    $whereConditions[] = "(e.status IS NULL OR e.status = '' OR e.status IN ('aprovado', 'pendente'))";

    $whereClause = implode(" AND ", $whereConditions);
    
    $sqlCount = "SELECT COUNT(*) as total FROM eventos e WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);

    if (!empty($params)) {
        $stmtCount->bind_param($types, ...$params);
    }

    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $totalEventos = $resultCount->fetch_assoc()['total'];
    $stmtCount->close();

    // Verificar se colunas opcionais existem na tabela
    $hasInstituicaoId = false;
    $hasStatus = false;
    $hasIdCategoria = false;
    $columnsResult = $conn->query("SHOW COLUMNS FROM eventos");
    if ($columnsResult) {
        while ($col = $columnsResult->fetch_assoc()) {
            if (strtolower($col['Field']) === 'instituicao_id') $hasInstituicaoId = true;
            if (strtolower($col['Field']) === 'status') $hasStatus = true;
            if (strtolower($col['Field']) === 'id_categoria') $hasIdCategoria = true;
        }
    }

    $selectExtra = "";
    $joinExtra = "";
    if ($hasInstituicaoId) {
        $selectExtra .= ", i.nome as instituicao_nome";
        $joinExtra .= " LEFT JOIN instituicoes i ON e.instituicao_id = i.id";
    }
    if ($hasIdCategoria) {
        $selectExtra .= ", c.nome as categoria_nome";
        $joinExtra .= " LEFT JOIN categorias c ON e.id_categoria = c.id";
    }

    $sqlEventos = "SELECT e.* {$selectExtra}
                   FROM eventos e {$joinExtra}
                   WHERE {$whereClause}
                   ORDER BY e.data DESC
                   LIMIT ? OFFSET ?";

    $stmtEventos = $conn->prepare($sqlEventos);

    if (!$stmtEventos) {
        logError("Erro ao preparar query de eventos", ['error' => $conn->error]);
        sendError("Erro ao carregar eventos", 500);
    }

    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";

    if (!empty($params)) {
        $stmtEventos->bind_param($types, ...$params);
    }

    $stmtEventos->execute();
    $resultEventos = $stmtEventos->get_result();

    $eventos = [];
    while ($evento = $resultEventos->fetch_assoc()) {
        $eventos[] = [
            'id' => (int)$evento['id'],
            'nome' => $evento['nome'],
            'descricao' => $evento['descricao'],
            'data' => $evento['data'],
            'hora' => $evento['hora'] ?? null,
            'localizacao' => $evento['localizacao'],
            'tipo' => $evento['tipo'],
            'site_inscricao' => $evento['site_inscricao'] ?? null,
            'evento_pago' => (int)($evento['evento_pago'] ?? 0),
            'preco' => isset($evento['preco']) && $evento['preco'] ? (float)$evento['preco'] : null,
            'data_criacao' => $evento['data_criacao'] ?? null,
            'imagem_url' => $evento['imagem_url'] ?? null,
            'instituicao_id' => isset($evento['instituicao_id']) ? (int)$evento['instituicao_id'] : null,
            'instituicao_nome' => $evento['instituicao_nome'] ?? null,
            'id_categoria' => isset($evento['id_categoria']) ? (int)$evento['id_categoria'] : null,
            'categoria_nome' => $evento['categoria_nome'] ?? null,
            'status' => $evento['status'] ?? null
        ];
    }

    $stmtEventos->close();

    $totalPages = $totalEventos > 0 ? ceil($totalEventos / $limit) : 0;

    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => (int)$totalEventos,
        'total_pages' => $totalPages
    ];

    // Buscar categorias (tipos) distintas dos eventos aprovados/admin
    $categorias = [];
    $sqlCats = "SELECT DISTINCT tipo FROM eventos WHERE tipo IS NOT NULL AND tipo != '' AND (status IS NULL OR status = '' OR status = 'aprovado') ORDER BY tipo";
    $resCats = $conn->query($sqlCats);
    if ($resCats) {
        while ($row = $resCats->fetch_assoc()) {
            $categorias[] = $row['tipo'];
        }
    }

    sendSuccess(
        ['eventos' => $eventos, 'pagination' => $pagination, 'categorias' => $categorias],
        "Eventos carregados com sucesso",
        200
    );
}

// ============================================
// POST - CRIAR NOVO EVENTO
// ============================================

elseif ($method === 'POST') {
    $admin = validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['nome', 'descricao', 'data', 'hora', 'localizacao', 'tipo'];
    validateRequired($data, $requiredFields);
    
    $nome = sanitize($data['nome']);
    $descricao = sanitize($data['descricao']);
    $data_evento = sanitize($data['data']);
    $hora = sanitize($data['hora']);
    $localizacao = sanitize($data['localizacao']);
    $tipo = sanitize($data['tipo']);
    $imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
    
    // Novos campos opcionais
    $site_inscricao = isset($data['site_inscricao']) ? sanitize($data['site_inscricao']) : null;
    $evento_pago = isset($data['evento_pago']) ? (int)$data['evento_pago'] : 0;
    $preco = null;
    
    // Se evento é pago, validar e guardar preço
    if ($evento_pago == 1 && isset($data['preco'])) {
        $preco = (float)$data['preco'];
        if ($preco < 0) {
            sendError("O preço não pode ser negativo", 400);
        }
    }
    
   $sqlInsert = "INSERT INTO eventos 
              (nome, descricao, data, hora, localizacao, tipo, site_inscricao, evento_pago, preco, imagem_url, data_criacao) 
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
    
    $stmtInsert = $conn->prepare($sqlInsert);
    
    if (!$stmtInsert) {
        logError("Erro ao preparar inserção de evento", ['error' => $conn->error]);
        sendError("Erro ao criar evento", 500);
    }
    
    $stmtInsert->bind_param(
    "sssssssids",
    $nome,
    $descricao,
    $data_evento,
    $hora,
    $localizacao,
    $tipo,
    $site_inscricao,
    $evento_pago,
    $preco,
    $imagem_url
);
    
    if (!$stmtInsert->execute()) {
        $stmtInsert->close();
        logError("Erro ao executar inserção de evento", ['error' => $conn->error]);
        sendError("Erro ao criar evento", 500);
    }
    
    $id_evento = $conn->insert_id;
    $stmtInsert->close();

    logActivity("Evento criado", [
        'id_evento' => $id_evento,
        'nome' => $nome,
        'evento_pago' => $evento_pago,
        'preco' => $preco
    ]);

    // Enviar notificação push (em background, não bloqueia)
    ob_start();
    try {
        @notifyNewEvento($conn, $nome, $id_evento);
    } catch (Exception $e) {
        error_log("Erro ao enviar notificação: " . $e->getMessage());
    } catch (Error $e) {
        error_log("Erro fatal ao enviar notificação: " . $e->getMessage());
    }
    ob_end_clean();

    sendSuccess(
        ['id_evento' => $id_evento],
        "Evento criado com sucesso",
        201
    );
}

// ============================================
// PUT - EDITAR EVENTO
// ============================================

elseif ($method === 'PUT') {
    $admin = validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_evento'];
    validateRequired($data, $requiredFields);
    
    $id_evento = (int)$data['id_evento'];
    
    if (!eventoExists($conn, $id_evento)) {
        sendError("Evento não encontrado", 404);
    }
    
    $updateFields = [];
    $params = [];
    $types = "";
    
    if (isset($data['nome'])) {
        $updateFields[] = "nome = ?";
        $params[] = sanitize($data['nome']);
        $types .= "s";
    }
    
    if (isset($data['descricao'])) {
        $updateFields[] = "descricao = ?";
        $params[] = sanitize($data['descricao']);
        $types .= "s";
    }
    
    if (isset($data['data'])) {
        $updateFields[] = "data = ?";
        $params[] = sanitize($data['data']);
        $types .= "s";
    }
    
    if (isset($data['hora'])) {
        $updateFields[] = "hora = ?";
        $params[] = sanitize($data['hora']);
        $types .= "s";
    }
    
    if (isset($data['localizacao'])) {
        $updateFields[] = "localizacao = ?";
        $params[] = sanitize($data['localizacao']);
        $types .= "s";
    }
    
    if (isset($data['tipo'])) {
        $updateFields[] = "tipo = ?";
        $params[] = sanitize($data['tipo']);
        $types .= "s";
    }

    // Novos campos
if (isset($data['imagem_url'])) {
    $updateFields[] = "imagem_url = ?";
    $params[] = $data['imagem_url'] ? sanitize($data['imagem_url']) : null;
    $types .= "s";
}
    
    // Novos campos
    if (isset($data['site_inscricao'])) {
        $updateFields[] = "site_inscricao = ?";
        $params[] = $data['site_inscricao'] ? sanitize($data['site_inscricao']) : null;
        $types .= "s";
    }
    
    if (isset($data['evento_pago'])) {
        $updateFields[] = "evento_pago = ?";
        $params[] = (int)$data['evento_pago'];
        $types .= "i";
    }
    
    if (isset($data['preco'])) {
        $updateFields[] = "preco = ?";
        $precoValue = $data['preco'] !== null ? (float)$data['preco'] : null;
        
        if ($precoValue !== null && $precoValue < 0) {
            sendError("O preço não pode ser negativo", 400);
        }
        
        $params[] = $precoValue;
        $types .= "d";
    }
    
    if (empty($updateFields)) {
        sendError("Nenhum campo para atualizar", 400);
    }
    
    $params[] = $id_evento;
    $types .= "i";
    
    $sqlUpdate = "UPDATE eventos SET " . implode(", ", $updateFields) . " WHERE id = ?";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        logError("Erro ao preparar atualização de evento", ['error' => $conn->error]);
        sendError("Erro ao atualizar evento", 500);
    }
    
    $stmtUpdate->bind_param($types, ...$params);
    
    if (!$stmtUpdate->execute()) {
        $stmtUpdate->close();
        logError("Erro ao executar atualização de evento", ['error' => $conn->error]);
        sendError("Erro ao atualizar evento", 500);
    }
    
    $stmtUpdate->close();
    
    logActivity("Evento editado", ['id_evento' => $id_evento]);
    
    sendSuccess(
        ['id_evento' => $id_evento],
        "Evento atualizado com sucesso",
        200
    );
}

// ============================================
// DELETE - REMOVER EVENTO
// ============================================

elseif ($method === 'DELETE') {
    $admin = validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_evento'];
    validateRequired($data, $requiredFields);
    
    $id_evento = (int)$data['id_evento'];
    
    if (!eventoExists($conn, $id_evento)) {
        sendError("Evento não encontrado", 404);
    }
    
    $sqlDeleteEvento = "DELETE FROM eventos WHERE id = ?";
    $stmtDeleteEvento = $conn->prepare($sqlDeleteEvento);
    
    if (!$stmtDeleteEvento) {
        logError("Erro ao preparar remoção de evento", ['error' => $conn->error]);
        sendError("Erro ao remover evento", 500);
    }
    
    $stmtDeleteEvento->bind_param("i", $id_evento);
    
    if (!$stmtDeleteEvento->execute()) {
        $stmtDeleteEvento->close();
        logError("Erro ao executar remoção de evento", ['error' => $conn->error]);
        sendError("Erro ao remover evento", 500);
    }
    
    $stmtDeleteEvento->close();
    
    logActivity("Evento removido", ['id_evento' => $id_evento]);
    
    sendSuccess(
        ['id_evento' => $id_evento],
        "Evento removido com sucesso",
        200
    );
}

else {
    sendError("Método não permitido", 405);
}

?>