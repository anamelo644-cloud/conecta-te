<?php
/**
 * ========================================
 * CONECTA-TE API - Login com Foto de Perfil
 * ========================================
 */

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

requirePost();

$data = getJsonInput();
validateRequired($data, ['email', 'password']);

$email = sanitize($data['email']);
$password = $data['password'];

validateEmail($email);

// 🔍 BUSCAR UTILIZADOR (INCLUINDO foto_perfil, idade, genero)
// Verificar se coluna conta_eliminada existe
$hasContaEliminada = false;
$colCheck = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'conta_eliminada'");
if ($colCheck && $colCheck->num_rows > 0) {
    $hasContaEliminada = true;
}

$sql = "SELECT
            id, nome, email, password, tipo, pontos,
            telefone, morada, data_nascimento, idade, genero,
            foto_perfil, data_criacao" . ($hasContaEliminada ? ", conta_eliminada" : "") . "
        FROM utilizadores
        WHERE email = ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar query de login", ['error' => $conn->error]);
    sendError("Erro interno no servidor", 500);
}

$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    $stmt->close();
    logActivity("LOGIN_FAILED", ['email' => $email, 'reason' => 'Email não encontrado']);
    sendError("Email ou password incorretos", 401);
}

$user = $result->fetch_assoc();
$stmt->close();

// Verificar se a conta foi eliminada
if (!empty($user['conta_eliminada']) && $user['conta_eliminada'] == 1) {
    sendError("Esta conta foi eliminada", 403);
}

// VERIFICAR PASSWORD
if (!verifyPassword($password, $user['password'])) {
    logActivity("LOGIN_FAILED", ['email' => $email, 'reason' => 'Password incorreta']);
    sendError("Email ou password incorretos", 401);
}

// ESTATÍSTICAS DO UTILIZADOR
$stats = [
    'eventos_participados' => 0,
    'recompensas_resgatadas' => 0,
    'certificados_obtidos' => 0
];

// Contar eventos
if (function_exists('tabelaExiste') && tabelaExiste($conn, 'participacoes')) {
    $sqlEventos = "SELECT COUNT(*) as total FROM participacoes WHERE id_utilizador = ?";
    $stmtEventos = $conn->prepare($sqlEventos);
    if ($stmtEventos) {
        $stmtEventos->bind_param("i", $user['id']);
        $stmtEventos->execute();
        $resultEventos = $stmtEventos->get_result();
        $stats['eventos_participados'] = (int)$resultEventos->fetch_assoc()['total'];
        $stmtEventos->close();
    }
}

// Contar recompensas
if (function_exists('tabelaExiste') && tabelaExiste($conn, 'utilizadores_recompensas')) {
    $sqlRec = "SELECT COUNT(*) as total FROM utilizadores_recompensas WHERE id_utilizador = ?";
    $stmtRec = $conn->prepare($sqlRec);
    if ($stmtRec) {
        $stmtRec->bind_param("i", $user['id']);
        $stmtRec->execute();
        $resultRec = $stmtRec->get_result();
        $stats['recompensas_resgatadas'] = (int)$resultRec->fetch_assoc()['total'];
        $stmtRec->close();
    }
}

// Contar certificados
if (function_exists('tabelaExiste') && tabelaExiste($conn, 'certificados')) {
    $sqlCert = "SELECT COUNT(*) as total FROM certificados WHERE id_utilizador = ?";
    $stmtCert = $conn->prepare($sqlCert);
    if ($stmtCert) {
        $stmtCert->bind_param("i", $user['id']);
        $stmtCert->execute();
        $resultCert = $stmtCert->get_result();
        $stats['certificados_obtidos'] = (int)$resultCert->fetch_assoc()['total'];
        $stmtCert->close();
    }
}

// CONSTRUIR URL DA FOTO DE PERFIL
$fotoPerfilUrl = null;

if (!empty($user['foto_perfil'])) {
    // Se já for URL completa (http/https)
    if (preg_match('/^https?:\/\//', $user['foto_perfil'])) {
        $fotoPerfilUrl = $user['foto_perfil'];
    } else {
        // Se for caminho relativo, construir URL completa
        $caminho = ltrim($user['foto_perfil'], '/');
        $fotoPerfilUrl = $baseApiUrl . '/' . $caminho;
    }
}

// CONSTRUIR RESPOSTA
$response = [
    'id' => (int)$user['id'],
    'nome' => $user['nome'],
    'email' => $user['email'],
    'tipo' => $user['tipo'],
    'pontos' => (int)$user['pontos'],
    'idade' => (int)$user['idade'],
    'genero' => $user['genero'],
    'telefone' => $user['telefone'],
    'morada' => $user['morada'],
    'data_nascimento' => $user['data_nascimento'],
    'foto_perfil' => $fotoPerfilUrl, // 📷 URL COMPLETA DA FOTO
    'data_criacao' => $user['data_criacao'],
    'stats' => $stats
];

// LOG DE SUCESSO
logActivity("LOGIN_SUCCESS", [
    'user_id' => $user['id'],
    'email' => $email,
    'tem_foto' => !empty($fotoPerfilUrl) ? 'sim' : 'nao',
    'foto_url' => $fotoPerfilUrl ?? 'null'
]);

// Gerar e guardar token de autenticação 
$hasAuthToken = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'auth_token'");
if ($hasAuthToken && $hasAuthToken->num_rows > 0) {
    $authToken = generateAuthToken();
    saveAuthToken($conn, $user['id'], $authToken);
    $response['token'] = $authToken;
}

sendSuccess($response, "Login realizado com sucesso", 200);
?>