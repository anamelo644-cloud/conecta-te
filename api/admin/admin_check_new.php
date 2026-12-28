<?php
/**
 * ========================================
 * CONECTA-TE API - Verificar Novas Entradas
 * ========================================
 * Endpoint leve para polling do painel admin.
 * Retorna contagens de entradas criadas desde um dado timestamp.
 */

require_once __DIR__ . '/admin_config.php';

if (getRequestMethod() !== 'GET') {
    sendError("Método não permitido", 405);
}

// Validar admin
$admin = validarAdmin($conn);

// Se since não for enviado ou for "init", devolver apenas o server_time atual sem contar nada
if (!isset($_GET['since']) || $_GET['since'] === 'init') {
    sendSuccess([
        'counts' => ['utilizadores'=>0,'eventos'=>0,'voluntariados'=>0,'projetos'=>0,'instituicoes'=>0,'participacoes'=>0],
        'details' => [],
        'total_new' => 0,
        'checked_since' => date('Y-m-d H:i:s'),
        'server_time' => date('Y-m-d H:i:s')
    ]);
}

// Timestamp da ultima verificacao (enviado pelo JS)
$since = $_GET['since'];

// Sanitizar timestamp
$since = $conn->real_escape_string($since);

$counts = [
    'utilizadores' => 0,
    'eventos' => 0,
    'voluntariados' => 0,
    'projetos' => 0,
    'instituicoes' => 0,
    'participacoes' => 0,
    'sugestoes' => 0,
    'reportes' => 0,
    'resgates' => 0,
];

$details = [];

// Verificar se coluna email_verificado existe
$colCheck = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
$emailVerifFilter = ($colCheck && $colCheck->num_rows > 0)
    ? " AND (email_verificado = 1 OR email_verificado IS NULL)"
    : "";

// 1. Novos utilizadores
$sql = "SELECT COUNT(*) as total FROM utilizadores WHERE data_criacao > ? AND tipo != 'admin'{$emailVerifFilter}";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['utilizadores'] = (int)$row['total'];
    $stmt->close();

    if ($counts['utilizadores'] > 0) {
        $sqlNames = "SELECT nome FROM utilizadores WHERE data_criacao > ? AND tipo != 'admin'{$emailVerifFilter} ORDER BY data_criacao DESC LIMIT 3";
        $stmtNames = $conn->prepare($sqlNames);
        if ($stmtNames) {
            $stmtNames->bind_param("s", $since);
            $stmtNames->execute();
            $resultNames = $stmtNames->get_result();
            $names = [];
            while ($r = $resultNames->fetch_assoc()) {
                $names[] = $r['nome'];
            }
            $stmtNames->close();
            $details['utilizadores'] = $names;
        }
    }
}

// 2. Novos eventos
$sql = "SELECT COUNT(*) as total FROM eventos WHERE data_criacao > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['eventos'] = (int)$row['total'];
    $stmt->close();
}

// 3. Novos voluntariados
$sql = "SELECT COUNT(*) as total FROM voluntariados WHERE data_criacao > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['voluntariados'] = (int)$row['total'];
    $stmt->close();
}

// 4. Novos projetos
$sql = "SELECT COUNT(*) as total FROM projetos WHERE data_criacao > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['projetos'] = (int)$row['total'];
    $stmt->close();
}

// 5. Novas instituicoes
$sql = "SELECT COUNT(*) as total FROM instituicoes WHERE criado_em > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['instituicoes'] = (int)$row['total'];
    $stmt->close();

    if ($counts['instituicoes'] > 0) {
        $sqlNames = "SELECT nome FROM instituicoes WHERE criado_em > ? ORDER BY criado_em DESC LIMIT 3";
        $stmtNames = $conn->prepare($sqlNames);
        if ($stmtNames) {
            $stmtNames->bind_param("s", $since);
            $stmtNames->execute();
            $resultNames = $stmtNames->get_result();
            $names = [];
            while ($r = $resultNames->fetch_assoc()) {
                $names[] = $r['nome'];
            }
            $stmtNames->close();
            $details['instituicoes'] = $names;
        }
    }
}

// 6. Novas participacoes
$sql = "SELECT COUNT(*) as total FROM participacoes WHERE data_submissao > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['participacoes'] = (int)$row['total'];
    $stmt->close();
}

// 7. Novas sugestoes
$sql = "SELECT COUNT(*) as total FROM sugestoes WHERE criado_em > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['sugestoes'] = (int)$row['total'];
    $stmt->close();
}

// 8. Novos reportes
$sql = "SELECT COUNT(*) as total FROM reportes WHERE criado_em > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['reportes'] = (int)$row['total'];
    $stmt->close();
}

// 9. Novos resgates (pedidos pendentes)
$sql = "SELECT COUNT(*) as total FROM utilizadores_recompensas WHERE data_resgate > ?";
$stmt = $conn->prepare($sql);
if ($stmt) {
    $stmt->bind_param("s", $since);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $counts['resgates'] = (int)$row['total'];
    $stmt->close();
}

// Total de novas entradas
$totalNew = array_sum($counts);

sendSuccess([
    'counts' => $counts,
    'details' => $details,
    'total_new' => $totalNew,
    'checked_since' => $since,
    'server_time' => date('Y-m-d H:i:s')
]);
?>
