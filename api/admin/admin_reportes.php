<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Reportes (Admin)
 * ========================================
 * Endpoint: admin/admin_reportes.php
 * Métodos: GET, PUT, DELETE
 */

require_once 'admin_config.php';

// Criar tabela se não existir
$conn->query("CREATE TABLE IF NOT EXISTS reportes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT DEFAULT NULL,
    id_instituicao INT DEFAULT NULL,
    origem VARCHAR(20) DEFAULT 'utilizador',
    tipo VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    id_conteudo INT DEFAULT NULL,
    tipo_conteudo VARCHAR(50) DEFAULT NULL,
    estado VARCHAR(50) DEFAULT 'pendente',
    notas_admin TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)");

// Adicionar colunas se não existirem
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS id_instituicao INT DEFAULT NULL");
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS origem VARCHAR(20) DEFAULT 'utilizador'");
$conn->query("ALTER TABLE reportes ADD COLUMN IF NOT EXISTS imagem_url VARCHAR(500) DEFAULT NULL");

$method = getRequestMethod();

// ============================================
// GET - Listar reportes
// ============================================
if ($method === 'GET') {
    $admin = validarAdmin($conn);

    $page   = max(1, (int)($_GET['page']  ?? 1));
    $limit  = min(50, max(1, (int)($_GET['limit'] ?? 20)));
    $offset = ($page - 1) * $limit;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : null;
    $tipo   = isset($_GET['tipo'])   ? sanitize($_GET['tipo'])   : null;

    $where  = ["r.id IS NOT NULL"];
    $params = [];
    $types  = "";

    if ($estado) { $where[] = "r.estado = ?"; $params[] = $estado; $types .= "s"; }
    if ($tipo)   { $where[] = "r.tipo = ?";   $params[] = $tipo;   $types .= "s"; }

    $whereClause = implode(" AND ", $where);

    // Contar total
    $stmtCount = $conn->prepare("SELECT COUNT(*) as total FROM reportes r WHERE $whereClause");
    if (!empty($params)) $stmtCount->bind_param($types, ...$params);
    $stmtCount->execute();
    $total = $stmtCount->get_result()->fetch_assoc()['total'];
    $stmtCount->close();

    // Buscar reportes
    $sql = "SELECT r.*,
                u.nome as nome_utilizador, u.email as email_utilizador,
                i.nome as nome_instituicao, i.email as email_instituicao,
                COALESCE(r.origem, 'utilizador') as origem
            FROM reportes r
            LEFT JOIN utilizadores u ON r.id_utilizador = u.id
            LEFT JOIN instituicoes i ON r.id_instituicao = i.id
            WHERE $whereClause
            ORDER BY r.criado_em DESC
            LIMIT $limit OFFSET $offset";

    $stmt = $conn->prepare($sql);
    if (!empty($params)) $stmt->bind_param($types, ...$params);
    $stmt->execute();
    $result = $stmt->get_result();

    $reportes = [];
    while ($row = $result->fetch_assoc()) {
        $reportes[] = $row;
    }
    $stmt->close();

    // Estatísticas
    $statsResult = $conn->query(
        "SELECT estado, COUNT(*) as total FROM reportes GROUP BY estado"
    );
    $stats = ['pendente' => 0, 'em_analise' => 0, 'resolvido' => 0, 'rejeitado' => 0];
    while ($row = $statsResult->fetch_assoc()) {
        $stats[$row['estado']] = (int)$row['total'];
    }

    sendSuccess([
        'reportes'      => $reportes,
        'estatisticas'   => $stats,
        'pagination'     => [
            'total'       => (int)$total,
            'page'        => $page,
            'limit'       => $limit,
            'total_pages' => (int)ceil($total / $limit),
        ]
    ]);
}

// ============================================
// PUT - Atualizar estado do reporte
// ============================================
elseif ($method === 'PUT') {
    $admin = validarAdmin($conn);
    $data  = getJsonInput();

    $id         = (int)($data['id'] ?? 0);
    $estado     = sanitize($data['estado'] ?? '');
    $notas_admin = isset($data['notas_admin']) ? sanitize($data['notas_admin']) : null;

    if (!$id) sendError("ID obrigatório.", 400);
    if (!in_array($estado, ['pendente', 'em_analise', 'resolvido', 'rejeitado'])) {
        sendError("Estado inválido.", 400);
    }

    $stmt = $conn->prepare("UPDATE reportes SET estado = ?, notas_admin = ? WHERE id = ?");
    $stmt->bind_param("ssi", $estado, $notas_admin, $id);

    if ($stmt->execute()) {
        $stmt->close();

        // Notificar utilizador quando o reporte é resolvido
        if ($estado === 'resolvido') {
            require_once __DIR__ . '/../notification_helper.php';
            $stmtUser = $conn->prepare("SELECT id_utilizador FROM reportes WHERE id = ?");
            $stmtUser->bind_param("i", $id);
            $stmtUser->execute();
            $resultUser = $stmtUser->get_result();
            if ($row = $resultUser->fetch_assoc()) {
                notifyReporteResolvido($conn, (int)$row['id_utilizador'], $notas_admin);
            }
            $stmtUser->close();
        }

        sendSuccess(['id' => $id], "Reporte atualizado.");
    } else {
        $stmt->close();
        sendError("Erro ao atualizar.", 500);
    }
}

// ============================================
// DELETE - Apagar reporte
// ============================================
elseif ($method === 'DELETE') {
    $admin = validarAdmin($conn);
    $data  = getJsonInput();

    $id = (int)($data['id'] ?? $_GET['id'] ?? 0);
    if (!$id) sendError("ID obrigatório.", 400);

    $stmt = $conn->prepare("DELETE FROM reportes WHERE id = ?");
    $stmt->bind_param("i", $id);

    if ($stmt->execute()) {
        $stmt->close();
        sendSuccess(['id' => $id], "Reporte apagado.");
    } else {
        $stmt->close();
        sendError("Erro ao apagar reporte.", 500);
    }
}

else {
    sendError("Método não permitido.", 405);
}
?>
