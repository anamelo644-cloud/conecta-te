<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Sugestões (Admin)
 * ========================================
 * Endpoint: admin/admin_sugestoes.php
 * Métodos: GET, PUT
 */

require_once 'admin_config.php';

// Criar tabela se não existir
$conn->query("CREATE TABLE IF NOT EXISTS sugestoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    localizacao VARCHAR(255),
    website VARCHAR(255),
    imagem_url VARCHAR(500),
    estado VARCHAR(50) DEFAULT 'pendente',
    notas_admin TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_utilizador) REFERENCES utilizadores(id)
)");

$method = getRequestMethod();

// ============================================
// GET - Listar sugestões
// ============================================
if ($method === 'GET') {
    $admin = validarAdmin($conn);

    $page   = max(1, (int)($_GET['page']  ?? 1));
    $limit  = min(50, max(1, (int)($_GET['limit'] ?? 20)));
    $offset = ($page - 1) * $limit;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;
    $tipo   = isset($_GET['tipo'])   ? sanitize($_GET['tipo'])   : null;

    $where  = ["s.id IS NOT NULL"];
    $params = [];
    $types  = "";

    if ($estado) { $where[] = "s.estado = ?"; $params[] = $estado; $types .= "s"; }
    if ($tipo)   { $where[] = "s.tipo = ?";   $params[] = $tipo;   $types .= "s"; }

    $whereClause = implode(" AND ", $where);

    // Contar total
    $stmtCount = $conn->prepare("SELECT COUNT(*) as total FROM sugestoes s WHERE $whereClause");
    if (!empty($params)) $stmtCount->bind_param($types, ...$params);
    $stmtCount->execute();
    $total = $stmtCount->get_result()->fetch_assoc()['total'];
    $stmtCount->close();

    // Buscar sugestões
    $sql = "SELECT s.*, u.nome as nome_utilizador, u.email as email_utilizador
            FROM sugestoes s
            LEFT JOIN utilizadores u ON s.id_utilizador = u.id
            WHERE $whereClause
            ORDER BY s.criado_em DESC
            LIMIT $limit OFFSET $offset";

    $stmt = $conn->prepare($sql);
    if (!empty($params)) $stmt->bind_param($types, ...$params);
    $stmt->execute();
    $result = $stmt->get_result();

    $sugestoes = [];
    while ($row = $result->fetch_assoc()) {
        $sugestoes[] = $row;
    }
    $stmt->close();

    // Estatísticas
    $statsResult = $conn->query(
        "SELECT estado, COUNT(*) as total FROM sugestoes GROUP BY estado"
    );
    $stats = ['pendente' => 0, 'visto' => 0, 'rejeitado' => 0];
    while ($row = $statsResult->fetch_assoc()) {
        $stats[$row['estado']] = (int)$row['total'];
    }

    sendSuccess([
        'sugestoes'     => $sugestoes,
        'estatisticas'  => $stats,
        'pagination'    => [
            'total'       => (int)$total,
            'page'        => $page,
            'limit'       => $limit,
            'total_pages' => (int)ceil($total / $limit),
        ]
    ]);
}

// ============================================
// PUT - Atualizar estado da sugestão
// ============================================
elseif ($method === 'PUT') {
    $admin = validarAdmin($conn);
    $data  = getJsonInput();

    $id         = (int)($data['id'] ?? 0);
    $estado     = sanitize($data['estado'] ?? '');
    $notas_admin = isset($data['notas_admin']) ? sanitize($data['notas_admin']) : null;

    if (!$id) sendError("ID obrigatório.", 400);
    if (!in_array($estado, ['pendente', 'visto', 'rejeitado'])) {
        sendError("Estado inválido.", 400);
    }

    $stmt = $conn->prepare("UPDATE sugestoes SET estado = ?, notas_admin = ? WHERE id = ?");
    $stmt->bind_param("ssi", $estado, $notas_admin, $id);

    if ($stmt->execute()) {
        $stmt->close();
        sendSuccess(['id' => $id], "Sugestão atualizada.");
    } else {
        $stmt->close();
        sendError("Erro ao atualizar.", 500);
    }
}

// ============================================
// DELETE - Apagar sugestão
// ============================================
elseif ($method === 'DELETE') {
    $admin = validarAdmin($conn);
    $data  = getJsonInput();

    $id = (int)($data['id'] ?? $_GET['id'] ?? 0);
    if (!$id) sendError("ID obrigatório.", 400);

    $stmt = $conn->prepare("DELETE FROM sugestoes WHERE id = ?");
    $stmt->bind_param("i", $id);

    if ($stmt->execute()) {
        $stmt->close();
        sendSuccess(['id' => $id], "Sugestão apagada.");
    } else {
        $stmt->close();
        sendError("Erro ao apagar sugestão.", 500);
    }
}

else {
    sendError("Método não permitido.", 405);
}
?>
