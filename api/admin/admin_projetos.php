<?php
require_once __DIR__ . '/admin_config.php';
require_once __DIR__ . '/../notification_helper.php';

$method = getRequestMethod();

// GET - LISTAR PROJETOS
if ($method === 'GET') {
    $admin = validarAdmin($conn);
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;
    
    $whereConditions = ["p.id > 0"];
    $params = [];
    $types = "";
    
    if ($search !== null) {
        $whereConditions[] = "(p.nome LIKE ? OR p.descricao LIKE ? OR p.organizacao LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "sss";
    }

    if ($tipo !== null) {
        $whereConditions[] = "p.tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }

    if ($estado !== null) {
        $whereConditions[] = "p.estado = ?";
        $params[] = $estado;
        $types .= "s";
    }

    // Só mostrar conteúdo aprovado ou criado pelo admin
    $whereConditions[] = "(p.status IS NULL OR p.status = '' OR p.status = 'aprovado')";

    $whereClause = implode(" AND ", $whereConditions);

    $sqlCount = "SELECT COUNT(*) as total FROM projetos p WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);

    if (!empty($params)) {
        $stmtCount->bind_param($types, ...$params);
    }

    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $totalProjetos = $resultCount->fetch_assoc()['total'];
    $stmtCount->close();

    // Verificar se colunas opcionais existem na tabela
    $hasInstituicaoId = false;
    $hasStatus = false;
    $columnsResult = $conn->query("SHOW COLUMNS FROM projetos");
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
        $joinExtra .= " LEFT JOIN instituicoes i ON p.instituicao_id = i.id";
    }

    $sqlProjetos = "SELECT p.* {$selectExtra}
                    FROM projetos p {$joinExtra}
                    WHERE {$whereClause}
                    ORDER BY p.data_criacao DESC
                    LIMIT ? OFFSET ?";

    $stmtProjetos = $conn->prepare($sqlProjetos);

    if (!$stmtProjetos) {
        logError("Erro ao preparar query de projetos", ['error' => $conn->error]);
        sendError("Erro ao carregar projetos", 500);
    }

    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";

    if (!empty($params)) {
        $stmtProjetos->bind_param($types, ...$params);
    }

    $stmtProjetos->execute();
    $resultProjetos = $stmtProjetos->get_result();

    $projetos = [];
    while ($proj = $resultProjetos->fetch_assoc()) {
        $projetos[] = [
            'id' => (int)$proj['id'],
            'nome' => $proj['nome'],
            'descricao' => $proj['descricao'] ?? null,
            'descricao_curta' => $proj['descricao_curta'] ?? null,
            'localizacao' => $proj['localizacao'] ?? null,
            'tipo' => $proj['tipo'] ?? null,
            'data_inicio' => $proj['data_inicio'] ?? null,
            'data_fim' => $proj['data_fim'] ?? null,
            'responsavel' => $proj['responsavel'] ?? null,
            'organizacao' => $proj['organizacao'] ?? null,
            'contacto_email' => $proj['contacto_email'] ?? null,
            'contacto_telefone' => $proj['contacto_telefone'] ?? null,
            'website' => $proj['website'] ?? null,
            'imagem_url' => $proj['imagem_url'] ?? null,
            'estado' => $proj['estado'] ?? null,
            'publico_alvo' => $proj['publico_alvo'] ?? null,
            'destinatario' => $proj['destinatario'] ?? null,
            'objetivos' => $proj['objetivos'] ?? null,
            'tarefas' => $proj['tarefas'] ?? null,
            'requisitos' => $proj['requisitos'] ?? null,
            'data_criacao' => $proj['data_criacao'] ?? null,
            'instituicao_id' => isset($proj['instituicao_id']) ? (int)$proj['instituicao_id'] : null,
            'instituicao_nome' => $proj['instituicao_nome'] ?? null,
            'status' => $proj['status'] ?? null
        ];
    }

    $stmtProjetos->close();
    
    $totalPages = $totalProjetos > 0 ? ceil($totalProjetos / $limit) : 0;
    
    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => (int)$totalProjetos,
        'total_pages' => $totalPages
    ];
    
    // Buscar tipos distintos dos projetos aprovados/admin
    $categorias = [];
    $sqlCats = "SELECT DISTINCT tipo FROM projetos WHERE tipo IS NOT NULL AND tipo != '' AND (status IS NULL OR status = '' OR status = 'aprovado') ORDER BY tipo";
    $resCats = $conn->query($sqlCats);
    if ($resCats) {
        while ($row = $resCats->fetch_assoc()) {
            $categorias[] = $row['tipo'];
        }
    }

    sendSuccess(
        ['projetos' => $projetos, 'pagination' => $pagination, 'categorias' => $categorias],
        "Projetos carregados com sucesso",
        200
    );
}

// POST - CRIAR PROJETO
elseif ($method === 'POST') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['nome', 'descricao', 'localizacao', 'tipo', 'organizacao'];
    validateRequired($data, $requiredFields);
    
    $nome = sanitize($data['nome']);
    $descricao = sanitize($data['descricao']);
    $descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : substr($descricao, 0, 200);
    $localizacao = sanitize($data['localizacao']);
    $tipo = sanitize($data['tipo']);
    $organizacao = sanitize($data['organizacao']);
    $data_inicio = isset($data['data_inicio']) ? sanitize($data['data_inicio']) : date('Y-m-d');
    $data_fim = isset($data['data_fim']) ? sanitize($data['data_fim']) : null;
    $responsavel = isset($data['responsavel']) ? sanitize($data['responsavel']) : null;
    $contacto_email = isset($data['contacto_email']) ? sanitize($data['contacto_email']) : null;
    $contacto_telefone = isset($data['contacto_telefone']) ? sanitize($data['contacto_telefone']) : null;
    $website = isset($data['website']) ? sanitize($data['website']) : null;
    $imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
    $publico_alvo = isset($data['publico_alvo']) ? sanitize($data['publico_alvo']) : null;
    $destinatario = isset($data['destinatario']) ? sanitize($data['destinatario']) : 'todos';
    $objetivos = isset($data['objetivos']) ? sanitize($data['objetivos']) : null;
    $tarefas = isset($data['tarefas']) ? sanitize($data['tarefas']) : null;
    $requisitos = isset($data['requisitos']) ? sanitize($data['requisitos']) : null;
    $estado = isset($data['estado']) ? sanitize($data['estado']) : 'ativo';

    $sqlInsert = "INSERT INTO projetos
              (nome, descricao, descricao_curta, localizacao, tipo,
               data_inicio, data_fim, responsavel, organizacao,
               contacto_email, contacto_telefone, website, imagem_url,
               estado, publico_alvo, destinatario, objetivos, tarefas, requisitos, data_criacao)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

    $stmtInsert = $conn->prepare($sqlInsert);

    if (!$stmtInsert) {
        logError("Erro ao preparar inserção de projeto", ['error' => $conn->error]);
        sendError("Erro ao criar projeto", 500);
    }

    $stmtInsert->bind_param("sssssssssssssssssss",
    $nome, $descricao, $descricao_curta, $localizacao, $tipo,
    $data_inicio, $data_fim, $responsavel, $organizacao,
    $contacto_email, $contacto_telefone, $website, $imagem_url,
    $estado, $publico_alvo, $destinatario, $objetivos, $tarefas, $requisitos
);
    
    if (!$stmtInsert->execute()) {
        $stmtInsert->close();
        logError("Erro ao executar inserção de projeto", ['error' => $conn->error]);
        sendError("Erro ao criar projeto", 500);
    }
    
    $id_projeto = $conn->insert_id;
    $stmtInsert->close();

    logActivity("Projeto criado", ['id_projeto' => $id_projeto, 'nome' => $nome]);

    // Enviar notificação push (em background, não bloqueia)
    ob_start();
    try {
        @notifyNewProjeto($conn, $nome, $id_projeto);
    } catch (Exception $e) {
        error_log("Erro ao enviar notificação: " . $e->getMessage());
    } catch (Error $e) {
        error_log("Erro fatal ao enviar notificação: " . $e->getMessage());
    }
    ob_end_clean();

    sendSuccess(
        ['id_projeto' => $id_projeto],
        "Projeto criado com sucesso",
        201
    );
}

// PUT - EDITAR PROJETO
elseif ($method === 'PUT') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_projeto'];
    validateRequired($data, $requiredFields);
    
    $id_projeto = (int)$data['id_projeto'];
    
    $sqlCheck = "SELECT id FROM projetos WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_projeto);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Projeto não encontrado", 404);
    }
    $stmtCheck->close();
    
    $updateFields = [];
    $params = [];
    $types = "";
    
    $allowedFields = [
    'nome' => 's', 'descricao' => 's', 'descricao_curta' => 's',
    'localizacao' => 's', 'tipo' => 's',
    'data_inicio' => 's', 'data_fim' => 's',
    'responsavel' => 's', 'organizacao' => 's',
    'contacto_email' => 's', 'contacto_telefone' => 's',
    'website' => 's', 'imagem_url' => 's',
    'estado' => 's', 'publico_alvo' => 's', 'destinatario' => 's', 'objetivos' => 's',
    'tarefas' => 's', 'requisitos' => 's'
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
    
    $params[] = $id_projeto;
    $types .= "i";
    
    $sqlUpdate = "UPDATE projetos SET " . implode(", ", $updateFields) . " WHERE id = ?";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        logError("Erro ao preparar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar projeto", 500);
    }
    
    $stmtUpdate->bind_param($types, ...$params);
    
    if (!$stmtUpdate->execute()) {
        $stmtUpdate->close();
        logError("Erro ao executar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar projeto", 500);
    }
    
    $stmtUpdate->close();
    
    logActivity("Projeto editado", ['id_projeto' => $id_projeto]);
    
    sendSuccess(
        ['id_projeto' => $id_projeto],
        "Projeto atualizado com sucesso",
        200
    );
}

// DELETE - REMOVER PROJETO
elseif ($method === 'DELETE') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_projeto'];
    validateRequired($data, $requiredFields);
    
    $id_projeto = (int)$data['id_projeto'];
    
    $sqlDeleteProjeto = "DELETE FROM projetos WHERE id = ?";
    $stmtDeleteProjeto = $conn->prepare($sqlDeleteProjeto);
    $stmtDeleteProjeto->bind_param("i", $id_projeto);
    
    if (!$stmtDeleteProjeto->execute()) {
        $stmtDeleteProjeto->close();
        logError("Erro ao remover projeto", ['error' => $conn->error]);
        sendError("Erro ao remover projeto", 500);
    }
    
    $stmtDeleteProjeto->close();
    
    logActivity("Projeto removido", ['id_projeto' => $id_projeto]);
    
    sendSuccess(
        ['id_projeto' => $id_projeto],
        "Projeto removido com sucesso",
        200
    );
}

else {
    sendError("Método não permitido", 405);
}
?>