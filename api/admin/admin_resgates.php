<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Resgates (Admin)
 * ========================================
 * GET → listar resgates com info de utilizador + recompensa
 * PUT → marcar como entregue / reverter para pendente
 */

require_once __DIR__ . '/admin_config.php';

$method = getRequestMethod();

// ─────────────────────────────────────────
// GET — listar
// ─────────────────────────────────────────
if ($method === 'GET') {
    validarAdmin($conn);

    $estado    = isset($_GET['estado'])    ? sanitize($_GET['estado'])    : null;
    $page      = isset($_GET['page'])      ? max(1, (int)$_GET['page'])  : 1;
    $limit     = isset($_GET['limit'])     ? min(100, (int)$_GET['limit']) : 50;
    $offset    = ($page - 1) * $limit;

    $where  = ['1=1'];
    $params = [];
    $types  = '';

    if ($estado && in_array($estado, ['pendente', 'entregue'])) {
        $where[]  = 'ur.estado = ?';
        $params[] = $estado;
        $types   .= 's';
    }

    $wc = implode(' AND ', $where);

    // Total
    $stmtCount = $conn->prepare("SELECT COUNT(*) AS n FROM utilizadores_recompensas ur WHERE $wc");
    if ($params) $stmtCount->bind_param($types, ...$params);
    $stmtCount->execute();
    $total = (int)$stmtCount->get_result()->fetch_assoc()['n'];
    $stmtCount->close();

    // Lista
    $paramsPage   = array_merge($params, [$limit, $offset]);
    $typesPage    = $types . 'ii';

    $stmt = $conn->prepare("
        SELECT
            ur.id,
            ur.id_utilizador,
            ur.id_recompensa,
            ur.estado,
            DATE_FORMAT(ur.data_resgate, '%d/%m/%Y %H:%i') AS data_resgate_fmt,
            u.nome  AS utilizador_nome,
            u.email AS utilizador_email,
            u.pontos AS utilizador_pontos,
            r.nome  AS recompensa_nome,
            r.categoria AS recompensa_categoria,
            r.pontos_necessarios
        FROM utilizadores_recompensas ur
        INNER JOIN utilizadores u  ON ur.id_utilizador  = u.id
        INNER JOIN recompensas  r  ON ur.id_recompensa  = r.id
        WHERE $wc
        ORDER BY ur.data_resgate DESC
        LIMIT ? OFFSET ?
    ");
    $stmt->bind_param($typesPage, ...$paramsPage);
    $stmt->execute();
    $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
    $stmt->close();

    // Estatísticas
    $stats = $conn->query("SELECT
        COUNT(*) AS total,
        SUM(CASE WHEN estado='pendente'  THEN 1 ELSE 0 END) AS pendentes,
        SUM(CASE WHEN estado='entregue'  THEN 1 ELSE 0 END) AS entregues
        FROM utilizadores_recompensas")->fetch_assoc();

    sendSuccess([
        'resgates'     => $rows,
        'total'        => $total,
        'estatisticas' => $stats,
        'pagination'   => ['page' => $page, 'limit' => $limit, 'total' => $total, 'pages' => max(1, ceil($total / $limit))],
    ], 'OK', 200);
}

// ─────────────────────────────────────────
// PUT — actualizar estado
// ─────────────────────────────────────────
elseif ($method === 'PUT') {
    validarAdmin($conn);
    $data = getJsonInput();
    validateRequired($data, ['id', 'estado']);

    $id     = (int)$data['id'];
    $estado = sanitize($data['estado']);

    if (!in_array($estado, ['pendente', 'entregue'])) {
        sendError("Estado inválido. Use 'pendente' ou 'entregue'.", 400);
    }

    $check = $conn->prepare("SELECT id FROM utilizadores_recompensas WHERE id = ?");
    $check->bind_param('i', $id);
    $check->execute();
    if ($check->get_result()->num_rows === 0) sendError('Resgate não encontrado', 404);
    $check->close();

    $stmt = $conn->prepare("UPDATE utilizadores_recompensas SET estado = ? WHERE id = ?");
    $stmt->bind_param('si', $estado, $id);

    if ($stmt->execute()) {
        $stmt->close();
        logActivity("Resgate atualizado", ['id' => $id, 'novo_estado' => $estado]);
        sendSuccess(['id' => $id, 'estado' => $estado], "Estado actualizado com sucesso", 200);
    } else {
        $stmt->close();
        sendError("Erro ao atualizar: " . $conn->error, 500);
    }
}

else {
    sendError("Método não permitido", 405);
}
?>
