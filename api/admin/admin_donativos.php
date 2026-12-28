<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Donativos (Admin)
 * ========================================
 * Endpoint: admin_donativos.php
 * Métodos: GET, POST, PUT, DELETE
 */

require_once 'admin_config.php';
require_once __DIR__ . '/../notification_helper.php';

$method = getRequestMethod();

// GET - LISTAR DONATIVOS
if ($method === 'GET') {
    $admin = validarAdmin($conn);
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;
    
    $whereConditions = ["1=1"];
    $params = [];
    $types = "";
    
    if ($search !== null) {
        $whereConditions[] = "(d.nome LIKE ? OR d.descricao LIKE ? OR d.organizacao LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "sss";
    }

    if ($tipo !== null) {
        $whereConditions[] = "d.tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }

    if ($estado !== null) {
        $whereConditions[] = "d.estado = ?";
        $params[] = $estado;
        $types .= "s";
    }

    // Só mostrar conteúdo aprovado ou criado pelo admin
    $whereConditions[] = "(d.status IS NULL OR d.status = '' OR d.status = 'aprovado')";

    $whereClause = implode(" AND ", $whereConditions);

    $sqlCount = "SELECT COUNT(*) as total FROM donativos d WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);

    if (!empty($params)) {
        $stmtCount->bind_param($types, ...$params);
    }

    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $totalDonativos = $resultCount->fetch_assoc()['total'];
    $stmtCount->close();

    // Verificar se colunas opcionais existem na tabela
    $hasInstituicaoId = false;
    $hasStatus = false;
    $columnsResult = $conn->query("SHOW COLUMNS FROM donativos");
    if ($columnsResult) {
        while ($col = $columnsResult->fetch_assoc()) {
            if (strtolower($col['Field']) === 'instituicao_id') $hasInstituicaoId = true;
            if (strtolower($col['Field']) === 'status') $hasStatus = true;
        }
    }

    $selectExtra = "";
    $joinExtra = "";
    if ($hasInstituicaoId) {
        $selectExtra .= ", i.nome as instituicao_nome";
        $joinExtra .= " LEFT JOIN instituicoes i ON d.instituicao_id = i.id";
    }

    $sqlDonativos = "SELECT d.* {$selectExtra}
                     FROM donativos d {$joinExtra}
                     WHERE {$whereClause}
                     ORDER BY d.criado_em DESC
                     LIMIT ? OFFSET ?";

    $stmtDonativos = $conn->prepare($sqlDonativos);

    if (!$stmtDonativos) {
        logError("Erro ao preparar query de donativos", ['error' => $conn->error]);
        sendError("Erro ao carregar donativos", 500);
    }

    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";

    if (!empty($params)) {
        $stmtDonativos->bind_param($types, ...$params);
    }

    $stmtDonativos->execute();
    $resultDonativos = $stmtDonativos->get_result();

    $donativos = [];
    while ($don = $resultDonativos->fetch_assoc()) {
        $donativos[] = [
            'id' => (int)$don['id'],
            'nome' => $don['nome'],
            'descricao' => $don['descricao'] ?? null,
            'descricao_curta' => $don['descricao_curta'] ?? null,
            'organizacao' => $don['organizacao'] ?? null,
            'localizacao' => $don['localizacao'] ?? null,
            'tipo' => $don['tipo'] ?? null,
            'categoria' => $don['categoria'] ?? null,
            'estado' => $don['estado'] ?? null,
            'imagem_url' => $don['imagem_url'] ?? null,
            'itens_precisos' => $don['itens_precisos'] ?? null,
            'como_doar' => $don['como_doar'] ?? null,
            'horario_recepcao' => $don['horario_recepcao'] ?? null,
            'contacto_email' => $don['contacto_email'] ?? null,
            'contacto_telefone' => $don['contacto_telefone'] ?? null,
            'publico_alvo' => $don['publico_alvo'] ?? null,
            'criado_em' => $don['criado_em'] ?? null,
            'instituicao_id' => isset($don['instituicao_id']) ? (int)$don['instituicao_id'] : null,
            'instituicao_nome' => $don['instituicao_nome'] ?? null,
            'status' => $don['status'] ?? null
        ];
    }

    $stmtDonativos->close();
    
    $totalPages = $totalDonativos > 0 ? ceil($totalDonativos / $limit) : 0;
    
    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => (int)$totalDonativos,
        'total_pages' => $totalPages
    ];
    
    // Buscar tipos distintos dos donativos aprovados/admin
    $categorias = [];
    $sqlCats = "SELECT DISTINCT tipo FROM donativos WHERE tipo IS NOT NULL AND tipo != '' AND (status IS NULL OR status = '' OR status = 'aprovado') ORDER BY tipo";
    $resCats = $conn->query($sqlCats);
    if ($resCats) {
        while ($row = $resCats->fetch_assoc()) {
            $categorias[] = $row['tipo'];
        }
    }

    sendSuccess(
        ['donativos' => $donativos, 'pagination' => $pagination, 'categorias' => $categorias],
        "Donativos carregados com sucesso",
        200
    );
}

// POST - CRIAR DONATIVO
elseif ($method === 'POST') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['nome', 'descricao', 'organizacao', 'localizacao', 'tipo', 'contacto_email'];
    validateRequired($data, $requiredFields);
    
    $nome = sanitize($data['nome']);
    $descricao = sanitize($data['descricao']);
    $descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : substr($descricao, 0, 150);
    $organizacao = sanitize($data['organizacao']);
    $localizacao = sanitize($data['localizacao']);
    $tipo = sanitize($data['tipo']);
    $categoria = isset($data['categoria']) ? sanitize($data['categoria']) : '';
    $estado = isset($data['estado']) ? sanitize($data['estado']) : 'ativo';
    $imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
    $itens_precisos = isset($data['itens_precisos']) ? sanitize($data['itens_precisos']) : '';
    $como_doar = isset($data['como_doar']) ? sanitize($data['como_doar']) : '';
    $horario_recepcao = isset($data['horario_recepcao']) ? sanitize($data['horario_recepcao']) : '';
    $contacto_email = sanitize($data['contacto_email']);
    $contacto_telefone = isset($data['contacto_telefone']) ? sanitize($data['contacto_telefone']) : null;
    $publico_alvo = isset($data['publico_alvo']) ? sanitize($data['publico_alvo']) : 'todos';

    $sqlInsert = "INSERT INTO donativos
                  (nome, descricao, descricao_curta, organizacao, localizacao, tipo, categoria,
                   estado, imagem_url, itens_precisos, como_doar, horario_recepcao,
                   contacto_email, contacto_telefone, publico_alvo, criado_em)
                  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
    
    $stmtInsert = $conn->prepare($sqlInsert);
    
    if (!$stmtInsert) {
        logError("Erro ao preparar inserção de donativo", ['error' => $conn->error]);
        sendError("Erro ao criar donativo", 500);
    }
    
    $stmtInsert->bind_param("sssssssssssssss",
        $nome, $descricao, $descricao_curta, $organizacao, $localizacao, $tipo,
        $categoria, $estado, $imagem_url, $itens_precisos, $como_doar,
        $horario_recepcao, $contacto_email, $contacto_telefone, $publico_alvo
    );
    
    if (!$stmtInsert->execute()) {
        $stmtInsert->close();
        logError("Erro ao executar inserção de donativo", ['error' => $conn->error]);
        sendError("Erro ao criar donativo", 500);
    }
    
    $id_donativo = $conn->insert_id;
    $stmtInsert->close();

    logActivity("Donativo criado", ['id_donativo' => $id_donativo, 'nome' => $nome]);

    // Enviar notificação push (em background, não bloqueia)
    ob_start();
    try {
        @notifyNewDonativo($conn, $nome, $id_donativo);
    } catch (Exception $e) {
        error_log("Erro ao enviar notificação: " . $e->getMessage());
    } catch (Error $e) {
        error_log("Erro fatal ao enviar notificação: " . $e->getMessage());
    }
    ob_end_clean();

    sendSuccess(
        ['id_donativo' => $id_donativo],
        "Donativo criado com sucesso",
        201
    );
}

// PUT - EDITAR DONATIVO
elseif ($method === 'PUT') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_donativo'];
    validateRequired($data, $requiredFields);
    
    $id_donativo = (int)$data['id_donativo'];
    
    $sqlCheck = "SELECT id FROM donativos WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_donativo);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Donativo não encontrado", 404);
    }
    $stmtCheck->close();
    
    $updateFields = [];
    $params = [];
    $types = "";
    
    $allowedFields = [
        'nome' => 's', 'descricao' => 's', 'descricao_curta' => 's',
        'organizacao' => 's', 'localizacao' => 's', 'tipo' => 's',
        'categoria' => 's', 'estado' => 's', 'imagem_url' => 's',
        'itens_precisos' => 's', 'como_doar' => 's', 'horario_recepcao' => 's',
        'contacto_email' => 's', 'contacto_telefone' => 's', 'publico_alvo' => 's'
    ];
    
    foreach ($allowedFields as $field => $type) {
        if (isset($data[$field])) {
            $updateFields[] = "$field = ?";
            $params[] = sanitize($data[$field]);
            $types .= $type;
        }
    }
    
    if (empty($updateFields)) {
        sendError("Nenhum campo para atualizar", 400);
    }
    
    $params[] = $id_donativo;
    $types .= "i";
    
    $sqlUpdate = "UPDATE donativos SET " . implode(", ", $updateFields) . " WHERE id = ?";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        logError("Erro ao preparar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar donativo", 500);
    }
    
    $stmtUpdate->bind_param($types, ...$params);
    
    if (!$stmtUpdate->execute()) {
        $stmtUpdate->close();
        logError("Erro ao executar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar donativo", 500);
    }
    
    $stmtUpdate->close();
    
    logActivity("Donativo editado", ['id_donativo' => $id_donativo]);
    
    sendSuccess(
        ['id_donativo' => $id_donativo],
        "Donativo atualizado com sucesso",
        200
    );
}

// DELETE - REMOVER DONATIVO
elseif ($method === 'DELETE') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_donativo'];
    validateRequired($data, $requiredFields);
    
    $id_donativo = (int)$data['id_donativo'];
    
    $sqlCheck = "SELECT id FROM donativos WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_donativo);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Donativo não encontrado", 404);
    }
    $stmtCheck->close();
    
    $sqlDelete = "DELETE FROM donativos WHERE id = ?";
    $stmtDelete = $conn->prepare($sqlDelete);
    $stmtDelete->bind_param("i", $id_donativo);
    
    if (!$stmtDelete->execute()) {
        $stmtDelete->close();
        logError("Erro ao remover donativo", ['error' => $conn->error]);
        sendError("Erro ao remover donativo", 500);
    }
    
    $stmtDelete->close();
    
    logActivity("Donativo removido", ['id_donativo' => $id_donativo]);
    
    sendSuccess(
        ['id_donativo' => $id_donativo],
        "Donativo removido com sucesso",
        200
    );
}

else {
    sendError("Método não permitido", 405);
}

?>