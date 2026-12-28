<?php
/**
 * ========================================
 * CONECTA-TE API - CRUD Recompensas (Admin)
 * ========================================
 * GET    → listar recompensas
 * POST   → criar recompensa
 * PUT    → editar recompensa
 * DELETE → apagar recompensa
 */

require_once __DIR__ . '/admin_config.php';

$method = getRequestMethod();

// ─────────────────────────────────────────
// GET — listar
// ─────────────────────────────────────────
if ($method === 'GET') {
    validarAdmin($conn);

    $search    = isset($_GET['search'])    ? sanitize($_GET['search'])    : null;
    $categoria = isset($_GET['categoria']) ? sanitize($_GET['categoria']) : null;

    $where  = ['1=1'];
    $params = [];
    $types  = '';

    if ($search) {
        $where[]  = '(nome LIKE ? OR descricao LIKE ?)';
        $like     = "%$search%";
        $params[] = $like;
        $params[] = $like;
        $types   .= 'ss';
    }
    if ($categoria) {
        $where[]  = 'categoria = ?';
        $params[] = $categoria;
        $types   .= 's';
    }

    $wc = implode(' AND ', $where);

    $stmt = $conn->prepare("SELECT * FROM recompensas WHERE $wc ORDER BY categoria, pontos_necessarios");
    if ($params) $stmt->bind_param($types, ...$params);
    $stmt->execute();
    $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
    $stmt->close();

    $stats = $conn->query("SELECT
        COUNT(*) AS total,
        SUM(disponivel) AS disponiveis,
        SUM(total_resgates) AS total_resgates,
        MIN(pontos_necessarios) AS min_pontos,
        MAX(pontos_necessarios) AS max_pontos
        FROM recompensas")->fetch_assoc();

    sendSuccess(['recompensas' => $rows, 'total' => count($rows), 'estatisticas' => $stats], 'OK', 200);
}

// ─────────────────────────────────────────
// POST — criar
// ─────────────────────────────────────────
elseif ($method === 'POST') {
    validarAdmin($conn);
    $data = getJsonInput();
    validateRequired($data, ['nome', 'pontos_necessarios', 'categoria']);

    $nome             = sanitize($data['nome']);
    $descricao        = isset($data['descricao'])        ? sanitize($data['descricao'])        : '';
    $pontos           = (int)$data['pontos_necessarios'];
    $categoria        = sanitize($data['categoria']);
    $disponivel       = isset($data['disponivel'])       ? (int)(bool)$data['disponivel']      : 1;
    $imagem_url       = isset($data['imagem_url'])       ? sanitize($data['imagem_url'])       : null;

    if ($pontos <= 0) sendError('Pontos necessários inválidos', 400);

    $valid_cats = ['Produtos', 'Vouchers', 'Experiências'];
    if (!in_array($categoria, $valid_cats)) sendError('Categoria inválida', 400);

    $stmt = $conn->prepare("INSERT INTO recompensas (nome, descricao, pontos_necessarios, categoria, disponivel, imagem_url) VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->bind_param('ssisis', $nome, $descricao, $pontos, $categoria, $disponivel, $imagem_url);

    if ($stmt->execute()) {
        $id = $stmt->insert_id;
        $stmt->close();
        logActivity("Recompensa criada", ['id' => $id, 'nome' => $nome]);
        sendSuccess(['id' => $id], "Recompensa criada com sucesso", 201);
    } else {
        $stmt->close();
        sendError("Erro ao criar recompensa: " . $conn->error, 500);
    }
}

// ─────────────────────────────────────────
// PUT — editar
// ─────────────────────────────────────────
elseif ($method === 'PUT') {
    validarAdmin($conn);
    $data = getJsonInput();
    validateRequired($data, ['id', 'nome', 'pontos_necessarios', 'categoria']);

    $id         = (int)$data['id'];
    $nome       = sanitize($data['nome']);
    $descricao  = isset($data['descricao'])  ? sanitize($data['descricao'])  : '';
    $pontos     = (int)$data['pontos_necessarios'];
    $categoria  = sanitize($data['categoria']);
    $disponivel = isset($data['disponivel']) ? (int)(bool)$data['disponivel'] : 1;
    $imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;

    $check = $conn->prepare("SELECT id FROM recompensas WHERE id = ?");
    $check->bind_param('i', $id);
    $check->execute();
    if ($check->get_result()->num_rows === 0) sendError('Recompensa não encontrada', 404);
    $check->close();

    $stmt = $conn->prepare("UPDATE recompensas SET nome=?, descricao=?, pontos_necessarios=?, categoria=?, disponivel=?, imagem_url=? WHERE id=?");
    $stmt->bind_param('ssisisi', $nome, $descricao, $pontos, $categoria, $disponivel, $imagem_url, $id);

    if ($stmt->execute()) {
        $stmt->close();
        logActivity("Recompensa editada", ['id' => $id]);
        sendSuccess(['id' => $id], "Recompensa atualizada com sucesso", 200);
    } else {
        $stmt->close();
        sendError("Erro ao atualizar: " . $conn->error, 500);
    }
}

// ─────────────────────────────────────────
// DELETE — apagar
// ─────────────────────────────────────────
elseif ($method === 'DELETE') {
    validarAdmin($conn);
    $data = getJsonInput();
    validateRequired($data, ['id']);
    $id = (int)$data['id'];

    // Verificar se há resgates pendentes
    $pendentes = $conn->prepare("SELECT COUNT(*) AS n FROM utilizadores_recompensas WHERE id_recompensa = ? AND estado = 'pendente'");
    $pendentes->bind_param('i', $id);
    $pendentes->execute();
    $np = (int)$pendentes->get_result()->fetch_assoc()['n'];
    $pendentes->close();

    if ($np > 0) {
        sendError("Não é possível apagar: existem $np resgate(s) pendente(s) associado(s).", 400);
    }

    $conn->begin_transaction();
    try {
        $d1 = $conn->prepare("DELETE FROM utilizadores_recompensas WHERE id_recompensa = ?");
        $d1->bind_param('i', $id);
        $d1->execute();
        $d1->close();

        $d2 = $conn->prepare("DELETE FROM recompensas WHERE id = ?");
        $d2->bind_param('i', $id);
        $d2->execute();
        $d2->close();

        $conn->commit();
        logActivity("Recompensa apagada", ['id' => $id]);
        sendSuccess(['id' => $id], "Recompensa apagada com sucesso", 200);
    } catch (Exception $e) {
        $conn->rollback();
        sendError("Erro ao apagar: " . $e->getMessage(), 500);
    }
}

else {
    sendError("Método não permitido", 405);
}
?>
