<?php
require_once __DIR__ . '/admin_config.php';
require_once __DIR__ . '/../notification_helper.php';

$method = getRequestMethod();

// GET - LISTAR VOLUNTARIADOS
if ($method === 'GET') {
    $admin = validarAdmin($conn);
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $categoria = isset($_GET['categoria']) ? sanitize($_GET['categoria']) : null;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;
    
    $whereConditions = ["1=1"];
    $params = [];
    $types = "";
    
    if ($search !== null) {
        $whereConditions[] = "(v.nome LIKE ? OR v.descricao LIKE ? OR v.organizacao LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "sss";
    }

    if ($categoria !== null) {
        $whereConditions[] = "v.categoria = ?";
        $params[] = $categoria;
        $types .= "s";
    }

    if ($estado !== null) {
        $whereConditions[] = "v.estado = ?";
        $params[] = $estado;
        $types .= "s";
    }

    // Só mostrar conteúdo aprovado ou criado pelo admin
    $whereConditions[] = "(v.status IS NULL OR v.status = '' OR v.status = 'aprovado')";

    $whereClause = implode(" AND ", $whereConditions);

    $sqlCount = "SELECT COUNT(*) as total FROM voluntariados v WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);

    if (!empty($params)) {
        $stmtCount->bind_param($types, ...$params);
    }

    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $totalVoluntariados = $resultCount->fetch_assoc()['total'];
    $stmtCount->close();

    // Verificar se colunas opcionais existem na tabela
    $hasInstituicaoId = false;
    $hasStatus = false;
    $columnsResult = $conn->query("SHOW COLUMNS FROM voluntariados");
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
        $joinExtra .= " LEFT JOIN instituicoes i ON v.instituicao_id = i.id";
    }

    $sqlVoluntariados = "SELECT v.* {$selectExtra}
                         FROM voluntariados v {$joinExtra}
                         WHERE {$whereClause}
                         ORDER BY v.data_criacao DESC
                         LIMIT ? OFFSET ?";

    $stmtVoluntariados = $conn->prepare($sqlVoluntariados);

    if (!$stmtVoluntariados) {
        logError("Erro ao preparar query de voluntariados", ['error' => $conn->error]);
        sendError("Erro ao carregar voluntariados", 500);
    }

    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";

    if (!empty($params)) {
        $stmtVoluntariados->bind_param($types, ...$params);
    }

    $stmtVoluntariados->execute();
    $resultVoluntariados = $stmtVoluntariados->get_result();

    $voluntariados = [];
    while ($vol = $resultVoluntariados->fetch_assoc()) {
        $voluntariados[] = [
            'id' => (int)$vol['id'],
            'nome' => $vol['nome'],
            'descricao' => $vol['descricao'] ?? null,
            'descricao_curta' => $vol['descricao_curta'] ?? null,
            'localizacao' => $vol['localizacao'] ?? null,
            'tipo' => $vol['tipo'] ?? null,
            'categoria' => $vol['categoria'] ?? null,
            'data_inicio' => $vol['data_inicio'] ?? null,
            'data_fim' => $vol['data_fim'] ?? null,
            'vagas_disponiveis' => (int)($vol['vagas_disponiveis'] ?? 0),
            'vagas_totais' => (int)($vol['vagas_totais'] ?? 0),
            'organizacao' => $vol['organizacao'] ?? null,
            'estado' => $vol['estado'] ?? null,
            'pontos_voluntariado' => (int)($vol['pontos_voluntariado'] ?? 0),
            'data_criacao' => $vol['data_criacao'] ?? null,
            'contacto_email' => $vol['contacto_email'] ?? null,
            'contacto_telefone' => $vol['contacto_telefone'] ?? null,
            'website' => $vol['website'] ?? null,
            'imagem_url' => $vol['imagem_url'] ?? null,
            'publico_alvo' => $vol['publico_alvo'] ?? null,
            'responsavel' => $vol['responsavel'] ?? null,
            'horario' => $vol['horario'] ?? null,
            'duracao_estimada' => $vol['duracao_estimada'] ?? null,
            'requisitos' => $vol['requisitos'] ?? null,
            'beneficios' => $vol['beneficios'] ?? null,
            'tarefas' => $vol['tarefas'] ?? null,
            'experiencia_necessaria' => $vol['experiencia_necessaria'] ?? null,
            'instituicao_id' => isset($vol['instituicao_id']) ? (int)$vol['instituicao_id'] : null,
            'instituicao_nome' => $vol['instituicao_nome'] ?? null,
            'status' => $vol['status'] ?? null
        ];
    }

    $stmtVoluntariados->close();
    
    $totalPages = $totalVoluntariados > 0 ? ceil($totalVoluntariados / $limit) : 0;
    
    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => (int)$totalVoluntariados,
        'total_pages' => $totalPages
    ];
    
    // Buscar categorias distintas dos voluntariados aprovados/admin
    $categorias = [];
    $sqlCats = "SELECT DISTINCT categoria FROM voluntariados WHERE categoria IS NOT NULL AND categoria != '' AND (status IS NULL OR status = '' OR status = 'aprovado') ORDER BY categoria";
    $resCats = $conn->query($sqlCats);
    if ($resCats) {
        while ($row = $resCats->fetch_assoc()) {
            $categorias[] = $row['categoria'];
        }
    }

    sendSuccess(
        ['voluntariados' => $voluntariados, 'pagination' => $pagination, 'categorias' => $categorias],
        "Voluntariados carregados com sucesso",
        200
    );
}

// POST - CRIAR VOLUNTARIADO
elseif ($method === 'POST') {
    validarAdmin($conn);

    $data = getJsonInput();

    $requiredFields = ['nome', 'descricao', 'localizacao', 'tipo', 'categoria', 'organizacao', 'vagas_totais'];
    validateRequired($data, $requiredFields);

    $nome = sanitize($data['nome']);
    $descricao = sanitize($data['descricao']);
    $descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : substr($descricao, 0, 200);
    $localizacao = sanitize($data['localizacao']);
    $tipo = sanitize($data['tipo']);
    $categoria = sanitize($data['categoria']);
    $organizacao = sanitize($data['organizacao']);
    $vagas_totais = (int)$data['vagas_totais'];
    $vagas_disponiveis = isset($data['vagas_disponiveis']) ? (int)$data['vagas_disponiveis'] : $vagas_totais;
    $data_inicio = isset($data['data_inicio']) ? sanitize($data['data_inicio']) : date('Y-m-d');
    $data_fim = isset($data['data_fim']) ? sanitize($data['data_fim']) : null;
    $pontos = isset($data['pontos_voluntariado']) ? (int)$data['pontos_voluntariado'] : 20;
    $imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
    $publico_alvo = isset($data['publico_alvo']) ? sanitize($data['publico_alvo']) : 'todos';
    $contacto_email = isset($data['contacto_email']) ? sanitize($data['contacto_email']) : null;
    $contacto_telefone = isset($data['contacto_telefone']) ? sanitize($data['contacto_telefone']) : null;
    $website = isset($data['website']) ? sanitize($data['website']) : null;
    $responsavel = isset($data['responsavel']) ? sanitize($data['responsavel']) : null;
    $estado = isset($data['estado']) ? sanitize($data['estado']) : 'ativo';

    $sqlInsert = "INSERT INTO voluntariados
                  (nome, descricao, descricao_curta, localizacao, tipo, categoria,
                   data_inicio, data_fim, vagas_disponiveis, vagas_totais, organizacao,
                   estado, pontos_voluntariado, imagem_url, publico_alvo,
                   contacto_email, contacto_telefone, website, responsavel, data_criacao)
                  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

    $stmtInsert = $conn->prepare($sqlInsert);

    if (!$stmtInsert) {
        logError("Erro ao preparar inserção de voluntariado", ['error' => $conn->error]);
        sendError("Erro ao criar voluntariado", 500);
    }

    $stmtInsert->bind_param("ssssssssiississssss",
        $nome, $descricao, $descricao_curta, $localizacao, $tipo, $categoria,
        $data_inicio, $data_fim, $vagas_disponiveis, $vagas_totais, $organizacao,
        $estado, $pontos, $imagem_url, $publico_alvo, $contacto_email, $contacto_telefone, $website, $responsavel
    );

    if (!$stmtInsert->execute()) {
        $stmtInsert->close();
        logError("Erro ao executar inserção de voluntariado", ['error' => $conn->error]);
        sendError("Erro ao criar voluntariado", 500);
    }

    $id_voluntariado = $conn->insert_id;
    $stmtInsert->close();

    logActivity("Voluntariado criado", ['id_voluntariado' => $id_voluntariado, 'nome' => $nome]);

    // Enviar notificação push (em background, não bloqueia)
    ob_start();
    try {
        @notifyNewVoluntariado($conn, $nome, $id_voluntariado);
    } catch (Exception $e) {
        error_log("Erro ao enviar notificação: " . $e->getMessage());
    } catch (Error $e) {
        error_log("Erro fatal ao enviar notificação: " . $e->getMessage());
    }
    ob_end_clean();

    sendSuccess(
        ['id_voluntariado' => $id_voluntariado],
        "Voluntariado criado com sucesso",
        201
    );
}

// PUT - EDITAR VOLUNTARIADO
elseif ($method === 'PUT') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_voluntariado'];
    validateRequired($data, $requiredFields);
    
    $id_voluntariado = (int)$data['id_voluntariado'];
    
    $sqlCheck = "SELECT id FROM voluntariados WHERE id = ?";
    $stmtCheck = $conn->prepare($sqlCheck);
    $stmtCheck->bind_param("i", $id_voluntariado);
    $stmtCheck->execute();
    $resultCheck = $stmtCheck->get_result();
    
    if ($resultCheck->num_rows === 0) {
        $stmtCheck->close();
        sendError("Voluntariado não encontrado", 404);
    }
    $stmtCheck->close();
    
    $updateFields = [];
    $params = [];
    $types = "";
    
    $allowedFields = [
        'nome' => 's', 'descricao' => 's', 'descricao_curta' => 's',
        'localizacao' => 's', 'tipo' => 's', 'categoria' => 's',
        'data_inicio' => 's', 'data_fim' => 's', 'organizacao' => 's',
        'vagas_disponiveis' => 'i', 'vagas_totais' => 'i',
        'pontos_voluntariado' => 'i', 'estado' => 's', 'imagem_url' => 's', 'publico_alvo' => 's',
        'contacto_email' => 's', 'contacto_telefone' => 's', 'website' => 's', 'responsavel' => 's',
        'horario' => 's', 'duracao_estimada' => 's', 'requisitos' => 's', 'beneficios' => 's', 'tarefas' => 's', 'experiencia_necessaria' => 's'
    ];
    
    foreach ($allowedFields as $field => $type) {
        if (isset($data[$field])) {
            $updateFields[] = "$field = ?";
            $params[] = $type === 'i' ? (int)$data[$field] : sanitize($data[$field]);
            $types .= $type;
        }
    }
    
    if (empty($updateFields)) {
        sendError("Nenhum campo para atualizar", 400);
    }
    
    $params[] = $id_voluntariado;
    $types .= "i";
    
    $sqlUpdate = "UPDATE voluntariados SET " . implode(", ", $updateFields) . " WHERE id = ?";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        logError("Erro ao preparar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar voluntariado", 500);
    }
    
    $stmtUpdate->bind_param($types, ...$params);
    
    if (!$stmtUpdate->execute()) {
        $stmtUpdate->close();
        logError("Erro ao executar atualização", ['error' => $conn->error]);
        sendError("Erro ao atualizar voluntariado", 500);
    }
    
    $stmtUpdate->close();
    
    logActivity("Voluntariado editado", ['id_voluntariado' => $id_voluntariado]);
    
    sendSuccess(
        ['id_voluntariado' => $id_voluntariado],
        "Voluntariado atualizado com sucesso",
        200
    );
}

// DELETE - REMOVER VOLUNTARIADO
elseif ($method === 'DELETE') {
    validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_voluntariado'];
    validateRequired($data, $requiredFields);
    
    $id_voluntariado = (int)$data['id_voluntariado'];
    
    $conn->begin_transaction();
    
    try {
        $sqlDeleteVoluntariado = "DELETE FROM voluntariados WHERE id = ?";
        $stmtDeleteVoluntariado = $conn->prepare($sqlDeleteVoluntariado);
        $stmtDeleteVoluntariado->bind_param("i", $id_voluntariado);
        $stmtDeleteVoluntariado->execute();
        $stmtDeleteVoluntariado->close();
        
        $conn->commit();
        
        logActivity("Voluntariado removido", ['id_voluntariado' => $id_voluntariado]);
        
        sendSuccess(
            ['id_voluntariado' => $id_voluntariado],
            "Voluntariado removido com sucesso",
            200
        );
        
    } catch (Exception $e) {
        $conn->rollback();
        logError("Erro ao remover voluntariado", ['error' => $e->getMessage()]);
        sendError("Erro ao remover voluntariado", 500);
    }
}

else {
    sendError("Método não permitido", 405);
}

