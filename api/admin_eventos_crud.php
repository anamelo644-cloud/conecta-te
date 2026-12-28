<?php
/**
 * ========================================
 * CONECTA-TE ADMIN - Gestão de Eventos (CRUD)
 * ========================================
 * Endpoint: admin_eventos_crud.php
 * Métodos: GET, POST, PUT, DELETE
 * Descrição: Adicionar, editar, remover e listar eventos
 */
require_once 'api_config.php';
require_once __DIR__ . '/admin/admin_config.php';

// Verificar se é admin (sessão)
$admin = validarAdmin($conn);

$metodo = getRequestMethod();

// ============================================
// GET - LISTAR EVENTOS OU VER DETALHES
// ============================================

if ($metodo === 'GET') {
    // Se tem ID, mostra detalhes de um evento específico
    if (isset($_GET['id'])) {
        $id_evento = (int)$_GET['id'];
        
        if ($id_evento <= 0) {
            sendError("ID de evento inválido", 400);
        }
        
        $sql = "SELECT 
                    e.id,
                    e.nome,
                    e.descricao,
                    e.localizacao,
                    e.tipo,
                    e.data,
                    e.id_categoria,
                    c.nome as categoria_nome,
                    (SELECT COUNT(*) FROM participacoes WHERE id_evento = e.id) as total_participantes
                FROM eventos e
                LEFT JOIN categorias c ON e.id_categoria = c.id
                WHERE e.id = ?";
        
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("i", $id_evento);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows === 0) {
            $stmt->close();
            sendError("Evento não encontrado", 404);
        }
        
        $evento = $result->fetch_assoc();
        $stmt->close();
        
        $evento['id'] = (int)$evento['id'];
        $evento['id_categoria'] = $evento['id_categoria'] ? (int)$evento['id_categoria'] : null;
        $evento['total_participantes'] = (int)$evento['total_participantes'];
        $evento['data_formatada'] = $evento['data'] ? date('d/m/Y', strtotime($evento['data'])) : null;
        
        sendSuccess($evento, "Evento carregado com sucesso", 200);
    }
    
    // Senão, lista todos os eventos
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $id_categoria = isset($_GET['id_categoria']) ? (int)$_GET['id_categoria'] : null;
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 50;
    $offset = ($page - 1) * $limit;
    
    $whereConditions = ["1=1"];
    $params = [];
    $types = "";
    
    if ($tipo !== null) {
        $whereConditions[] = "e.tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }
    
    if ($id_categoria !== null && $id_categoria > 0) {
        $whereConditions[] = "e.id_categoria = ?";
        $params[] = $id_categoria;
        $types .= "i";
    }
    
    if ($search !== null) {
        $whereConditions[] = "(e.nome LIKE ? OR e.descricao LIKE ?)";
        $params[] = "%{$search}%";
        $params[] = "%{$search}%";
        $types .= "ss";
    }
    
    $whereClause = implode(" AND ", $whereConditions);
    
    $sql = "SELECT 
                e.id,
                e.nome,
                e.descricao,
                e.localizacao,
                e.tipo,
                e.data,
                e.id_categoria,
                c.nome as categoria_nome,
                (SELECT COUNT(*) FROM participacoes WHERE id_evento = e.id) as total_participantes,
                (SELECT COUNT(*) FROM eventos e2 WHERE {$whereClause}) as total_registos
            FROM eventos e
            LEFT JOIN categorias c ON e.id_categoria = c.id
            WHERE {$whereClause}
            ORDER BY e.data DESC
            LIMIT ? OFFSET ?";
    
    $allParams = array_merge($params, $params);
    $allTypes = $types . $types . "ii";
    $allParams[] = $limit;
    $allParams[] = $offset;
    
    $stmt = $conn->prepare($sql);
    
    if (!$stmt) {
        logError("Erro ao preparar query de eventos", ['error' => $conn->error]);
        sendError("Erro ao buscar eventos", 500);
    }
    
    if (!empty($allParams)) {
        $stmt->bind_param($allTypes, ...$allParams);
    }
    
    $stmt->execute();
    $result = $stmt->get_result();
    
    $eventos = [];
    $totalEventos = 0;
    
    while ($row = $result->fetch_assoc()) {
        if ($totalEventos === 0) {
            $totalEventos = (int)$row['total_registos'];
        }
        
        unset($row['total_registos']);
        
        $eventos[] = [
            'id' => (int)$row['id'],
            'nome' => $row['nome'],
            'descricao' => $row['descricao'],
            'localizacao' => $row['localizacao'],
            'tipo' => $row['tipo'],
            'data' => $row['data'],
            'data_formatada' => $row['data'] ? date('d/m/Y', strtotime($row['data'])) : null,
            'id_categoria' => $row['id_categoria'] ? (int)$row['id_categoria'] : null,
            'categoria_nome' => $row['categoria_nome'],
            'total_participantes' => (int)$row['total_participantes']
        ];
    }
    
    $stmt->close();
    
    $totalPages = $totalEventos > 0 ? ceil($totalEventos / $limit) : 0;
    
    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => $totalEventos,
        'total_pages' => $totalPages
    ];
    
    sendSuccess([
        'eventos' => $eventos,
        'pagination' => $pagination
    ], "Eventos carregados com sucesso", 200);
}

// ============================================
// POST - ADICIONAR NOVO EVENTO
// ============================================

if ($metodo === 'POST') {
    $data = getJsonInput();
    
    validateRequired($data, ['nome', 'descricao', 'localizacao', 'tipo', 'data']);
    
    $nome = sanitize($data['nome']);
    $descricao = sanitize($data['descricao']);
    $localizacao = sanitize($data['localizacao']);
    $tipo = sanitize($data['tipo']);
    $data_evento = sanitize($data['data']);
    $id_categoria = isset($data['id_categoria']) ? (int)$data['id_categoria'] : null;
    
    // Validações
    if (strlen($nome) < 3 || strlen($nome) > 100) {
        sendError("O nome deve ter entre 3 e 100 caracteres", 400);
    }
    
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $data_evento)) {
        sendError("Formato de data inválido. Use YYYY-MM-DD", 400);
    }
    
    if ($id_categoria !== null && $id_categoria > 0) {
        // Verificar se categoria existe
        $sqlCat = "SELECT id FROM categorias WHERE id = ?";
        $stmtCat = $conn->prepare($sqlCat);
        $stmtCat->bind_param("i", $id_categoria);
        $stmtCat->execute();
        $resultCat = $stmtCat->get_result();
        
        if ($resultCat->num_rows === 0) {
            $stmtCat->close();
            sendError("Categoria não encontrada", 404);
        }
        
        $stmtCat->close();
    }
    
    // Inserir evento
    $sql = "INSERT INTO eventos (nome, descricao, localizacao, tipo, data, id_categoria) 
            VALUES (?, ?, ?, ?, ?, ?)";
    
    $stmt = $conn->prepare($sql);
    
    if (!$stmt) {
        logError("Erro ao preparar inserção de evento", ['error' => $conn->error]);
        sendError("Erro ao adicionar evento", 500);
    }
    
    $stmt->bind_param("sssssi", $nome, $descricao, $localizacao, $tipo, $data_evento, $id_categoria);
    
    if (!$stmt->execute()) {
        logError("Erro ao inserir evento", ['error' => $stmt->error]);
        $stmt->close();
        sendError("Erro ao adicionar evento. Tente novamente.", 500);
    }
    
    $novoEventoId = $stmt->insert_id;
    $stmt->close();
    
    logActivity("ADMIN_EVENTO_CRIADO", [
        'id_evento' => $novoEventoId,
        'nome' => $nome
    ]);
    
    sendSuccess([
        'id' => $novoEventoId,
        'nome' => $nome,
        'data' => $data_evento,
        'data_formatada' => date('d/m/Y', strtotime($data_evento))
    ], "Evento criado com sucesso!", 201);
}

// ============================================
// PUT - EDITAR EVENTO EXISTENTE
// ============================================

if ($metodo === 'PUT') {
    $data = getJsonInput();
    
    validateRequired($data, ['id']);
    
    $id_evento = (int)$data['id'];
    
    if ($id_evento <= 0) {
        sendError("ID de evento inválido", 400);
    }
    
    // Verificar se evento existe
    $sqlCheck = "SELECT id FROM eventos WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_evento);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Evento não encontrado", 404);
    }
    
    $stmtCheck->close();
    
    // Preparar campos para actualização
    $camposAtualizar = [];
    $valoresAtualizar = [];
    $types = "";
    
    if (isset($data['nome'])) {
        $nome = sanitize($data['nome']);
        
        if (strlen($nome) < 3 || strlen($nome) > 100) {
            sendError("O nome deve ter entre 3 e 100 caracteres", 400);
        }
        
        $camposAtualizar[] = "nome = ?";
        $valoresAtualizar[] = $nome;
        $types .= "s";
    }
    
    if (isset($data['descricao'])) {
        $descricao = sanitize($data['descricao']);
        $camposAtualizar[] = "descricao = ?";
        $valoresAtualizar[] = $descricao;
        $types .= "s";
    }
    
    if (isset($data['localizacao'])) {
        $localizacao = sanitize($data['localizacao']);
        $camposAtualizar[] = "localizacao = ?";
        $valoresAtualizar[] = $localizacao;
        $types .= "s";
    }
    
    if (isset($data['tipo'])) {
        $tipo = sanitize($data['tipo']);
        $camposAtualizar[] = "tipo = ?";
        $valoresAtualizar[] = $tipo;
        $types .= "s";
    }
    
    if (isset($data['data'])) {
        $data_evento = sanitize($data['data']);
        
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $data_evento)) {
            sendError("Formato de data inválido. Use YYYY-MM-DD", 400);
        }
        
        $camposAtualizar[] = "data = ?";
        $valoresAtualizar[] = $data_evento;
        $types .= "s";
    }
    
    if (isset($data['id_categoria'])) {
        $id_categoria = $data['id_categoria'] !== null ? (int)$data['id_categoria'] : null;
        
        if ($id_categoria !== null && $id_categoria > 0) {
            // Verificar se categoria existe
            $sqlCat = "SELECT id FROM categorias WHERE id = ?";
            $stmtCat = $conn->prepare($sqlCat);
            $stmtCat->bind_param("i", $id_categoria);
            $stmtCat->execute();
            $resultCat = $stmtCat->get_result();
            
            if ($resultCat->num_rows === 0) {
                $stmtCat->close();
                sendError("Categoria não encontrada", 404);
            }
            
            $stmtCat->close();
        }
        
        $camposAtualizar[] = "id_categoria = ?";
        $valoresAtualizar[] = $id_categoria;
        $types .= "i";
    }
    
    if (empty($camposAtualizar)) {
        sendError("Nenhum campo fornecido para actualização", 400);
    }
    
    // Executar actualização
    $sql = "UPDATE eventos SET " . implode(", ", $camposAtualizar) . " WHERE id = ?";
    $valoresAtualizar[] = $id_evento;
    $types .= "i";
    
    $stmt = $conn->prepare($sql);
    
    if (!$stmt) {
        logError("Erro ao preparar actualização de evento", ['error' => $conn->error]);
        sendError("Erro ao actualizar evento", 500);
    }
    
    $stmt->bind_param($types, ...$valoresAtualizar);
    
    if (!$stmt->execute()) {
        logError("Erro ao executar actualização de evento", ['error' => $stmt->error]);
        $stmt->close();
        sendError("Erro ao actualizar evento. Tente novamente.", 500);
    }
    
    if ($stmt->affected_rows === 0) {
        $stmt->close();
        sendError("Nenhuma alteração foi realizada", 400);
    }
    
    $stmt->close();
    
    logActivity("ADMIN_EVENTO_EDITADO", [
        'id_evento' => $id_evento,
        'campos_alterados' => array_map(function($c) { return explode(" = ", $c)[0]; }, $camposAtualizar)
    ]);
    
    sendSuccess([
        'id' => $id_evento
    ], "Evento actualizado com sucesso!", 200);
}

// ============================================
// DELETE - REMOVER EVENTO
// ============================================

if ($metodo === 'DELETE') {
    $data = getJsonInput();
    
    validateRequired($data, ['id']);
    
    $id_evento = (int)$data['id'];
    
    if ($id_evento <= 0) {
        sendError("ID de evento inválido", 400);
    }
    
    // Verificar se evento existe
    $sqlCheck = "SELECT nome FROM eventos WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_evento);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Evento não encontrado", 404);
    }
    
    $evento = $resultCheck->fetch_assoc();
    $stmtCheck->close();
    
    // Verificar se tem participantes
    $sqlParticipantes = "SELECT COUNT(*) as total FROM participacoes WHERE id_evento = ?";
    $stmtParticipantes = $conn->prepare($sqlParticipantes);
    $stmtParticipantes->bind_param("i", $id_evento);
    $stmtParticipantes->execute();
    $resultParticipantes = $stmtParticipantes->get_result();
    $totalParticipantes = $resultParticipantes->fetch_assoc()['total'];
    $stmtParticipantes->close();
    
    if ($totalParticipantes > 0) {
        sendError("Não é possível remover este evento porque já tem {$totalParticipantes} participante(s) inscrito(s). Considere desativar o evento em vez de o remover.", 400);
    }
    
    // Remover evento
    $sql = "DELETE FROM eventos WHERE id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("i", $id_evento);
    
    if (!$stmt->execute()) {
        logError("Erro ao remover evento", ['error' => $stmt->error]);
        $stmt->close();
        sendError("Erro ao remover evento. Tente novamente.", 500);
    }
    
    $stmt->close();
    
    logActivity("ADMIN_EVENTO_REMOVIDO", [
        'id_evento' => $id_evento,
        'nome' => $evento['nome']
    ]);
    
    sendSuccess([
        'id' => $id_evento
    ], "Evento removido com sucesso!", 200);
}

// Método não permitido
sendError("Método não permitido. Use GET, POST, PUT ou DELETE.", 405);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>