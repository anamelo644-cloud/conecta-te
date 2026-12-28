<?php
if (session_status() === PHP_SESSION_NONE) {
    $lifetime = 604800;
    session_set_cookie_params($lifetime);
    ini_set('session.gc_maxlifetime', $lifetime);
    session_start();
}

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Incluir configuração principal da API
require_once __DIR__ . '/../api_config.php';

/**
 * Validar se utilizador é administrador (com sessão PHP)
 */
function validarAdmin($conn) {
    // Verificar se existe sessão de admin ativa
    if (!isset($_SESSION['admin_id']) || empty($_SESSION['admin_id'])) {
        sendError("Sessão não autenticada. Faça login no painel admin.", 401);
    }

    $id_admin = (int)$_SESSION['admin_id'];

    // Verificar se o admin ainda existe e é válido na BD
    $sqlCheckAdmin = "SELECT tipo, nome, email FROM utilizadores WHERE id = ?";
    $stmtCheckAdmin = $conn->prepare($sqlCheckAdmin);

    if (!$stmtCheckAdmin) {
        sendError("Erro interno do servidor", 500);
    }

    $stmtCheckAdmin->bind_param("i", $id_admin);
    $stmtCheckAdmin->execute();
    $resultCheckAdmin = $stmtCheckAdmin->get_result();

    if ($resultCheckAdmin->num_rows === 0) {
        $stmtCheckAdmin->close();
        // Sessão inválida - destruir
        session_destroy();
        sendError("Sessão inválida. Faça login novamente.", 401);
    }

    $admin = $resultCheckAdmin->fetch_assoc();
    $stmtCheckAdmin->close();

    if ($admin['tipo'] !== 'admin') {
        session_destroy();
        sendError("Acesso negado. Apenas administradores podem aceder.", 403);
    }

    return [
        'id' => $id_admin,
        'nome' => $admin['nome'],
        'email' => $admin['email']
    ];
}

?>