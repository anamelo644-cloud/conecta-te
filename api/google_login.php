<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/api_config.php';
require_once __DIR__ . '/base_url.php';
require_once __DIR__ . '/google_token.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Método não permitido']);
    exit();
}

$input = json_decode(file_get_contents('php://input'), true);

// Email e google_id vêm do token confirmado, não do pedido
$contaGoogle = exigirLoginGoogle($input['id_token'] ?? null);
$email = $contaGoogle['email'];
$google_id = $contaGoogle['google_id'];
$nome = $contaGoogle['nome'] ?: 'Utilizador Google';

$stmt = $conn->prepare("SELECT * FROM utilizadores WHERE email = ? OR google_id = ? LIMIT 1");
$stmt->bind_param("ss", $email, $google_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $user = $result->fetch_assoc();
    
    if (empty($user['google_id'])) {
        $updateStmt = $conn->prepare("UPDATE utilizadores SET google_id = ? WHERE id = ?");
        $updateStmt->bind_param("si", $google_id, $user['id']);
        $updateStmt->execute();
        $updateStmt->close();
        $user['google_id'] = $google_id;
    }
    
    // Construir URL da foto de perfil
    $fotoPerfilUrl = null;
    if (!empty($user['foto_perfil'])) {
        if (preg_match('/^https?:\/\//', $user['foto_perfil'])) {
            $fotoPerfilUrl = $user['foto_perfil'];
        } else {
            $fotoPerfilUrl = $baseApiUrl . '/' . ltrim($user['foto_perfil'], '/');
        }
    }

    // Gerar e guardar token de autenticação
    $authToken = null;
    $hasAuthToken = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'auth_token'");
    if ($hasAuthToken && $hasAuthToken->num_rows > 0) {
        $authToken = generateAuthToken();
        saveAuthToken($conn, $user['id'], $authToken);
    }

    echo json_encode([
        'success' => true,
        'message' => 'Login com Google bem-sucedido',
        'data' => [
            'id_utilizador' => (int)$user['id'],
            'nome' => $user['nome'],
            'idade' => $user['idade'] ? (int)$user['idade'] : null,
            'genero' => $user['genero'],
            'email' => $user['email'],
            'tipo' => $user['tipo'],
            'foto_perfil' => $fotoPerfilUrl,
            'telefone' => $user['telefone'],
            'morada' => $user['morada'],
            'data_nascimento' => $user['data_nascimento'],
            'pontos' => (int)$user['pontos'],
            'google_id' => $user['google_id'],
            'data_criacao' => $user['data_criacao'],
            'token' => $authToken
        ]
    ]);
} else {
    // Utilizador não existe - requer registro
    // Retorna 404 para indicar que a app deve redirecionar para tela de registro
    http_response_code(404);
    echo json_encode([
        'success' => false,
        'message' => 'Utilizador nao encontrado. Necessario criar conta.',
        'requires_registration' => true,
        'google_data' => [
            'email' => $email,
            'nome' => $nome,
            'google_id' => $google_id
        ]
    ]);
}

$stmt->close();
$conn->close();
?>