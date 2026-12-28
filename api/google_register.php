<?php
/**
 * ========================================
 * CONECTA-TE API - Registo via Google
 * ========================================
 * Endpoint para criar conta usando dados do Google
 * Usado após o google_login.php retornar requires_registration=true
 */

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';
require_once __DIR__ . '/google_token.php';

requirePost();

$data = getJsonInput();

// Campos obrigatórios para registro via Google
$requiredFields = ['nome', 'tipo'];
validateRequired($data, $requiredFields);

// Email e google_id vêm do token confirmado, não do pedido
$contaGoogle = exigirLoginGoogle($data['id_token'] ?? null);
$email = $contaGoogle['email'];
$google_id = $contaGoogle['google_id'];

// Extrair e sanitizar dados
$nome = sanitize($data['nome']);
$tipo = sanitize($data['tipo']);

// Campos opcionais
$idade = isset($data['idade']) ? (int)$data['idade'] : null;
$genero = isset($data['genero']) ? sanitize($data['genero']) : null;
$fotoPerfil = isset($data['foto_perfil']) ? sanitize($data['foto_perfil']) : null;
$telefone = isset($data['telefone']) ? sanitize($data['telefone']) : null;
$morada = isset($data['morada']) ? sanitize($data['morada']) : null;
$data_nascimento = isset($data['data_nascimento']) ? sanitize($data['data_nascimento']) : null;

// ============================================
// VALIDACOES
// ============================================

validateEmail($email);
validateTipoUtilizador($tipo);

if ($idade !== null && ($idade < 13 || $idade > 120)) {
    sendError("A idade deve estar entre 13 e 120 anos", 400);
}

if ($genero !== null) {
    $generosValidos = ['feminino', 'masculino', 'outro', 'prefiro_nao_dizer'];
    if (!in_array($genero, $generosValidos)) {
        sendError("Genero invalido. Use: " . implode(', ', $generosValidos), 400);
    }
}

// Verificar se email ou google_id ja existe
$checkStmt = $conn->prepare("SELECT id FROM utilizadores WHERE email = ? OR google_id = ? LIMIT 1");
$checkStmt->bind_param("ss", $email, $google_id);
$checkStmt->execute();
$checkResult = $checkStmt->get_result();

if ($checkResult->num_rows > 0) {
    $checkStmt->close();
    sendError("Email ou conta Google ja registada", 409);
}
$checkStmt->close();

// ============================================
// CRIAR CONTA
// ============================================

// Gerar password aleatoria (utilizador usa Google para login)
$hashedPassword = password_hash(bin2hex(random_bytes(16)), PASSWORD_DEFAULT);

$sql = "INSERT INTO utilizadores (nome, idade, genero, email, password, tipo, google_id, foto_perfil, telefone, morada, data_nascimento, pontos, data_criacao)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, NOW())";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar statement de registo Google", ['error' => $conn->error]);
    sendError("Erro ao criar conta. Tente novamente.", 500);
}

$stmt->bind_param("sisssssssss", $nome, $idade, $genero, $email, $hashedPassword, $tipo, $google_id, $fotoPerfil, $telefone, $morada, $data_nascimento);

if (!$stmt->execute()) {
    $stmt->close();
    logError("Erro ao executar registo Google", ['error' => $conn->error, 'email' => $email]);
    sendError("Erro ao criar conta. Tente novamente.", 500);
}

$userId = $conn->insert_id;
$stmt->close();

// ============================================
// BUSCAR DADOS COMPLETOS
// ============================================

$sqlUser = "SELECT id, nome, idade, genero, email, tipo, pontos, foto_perfil, telefone, morada, data_nascimento, google_id, data_criacao
            FROM utilizadores WHERE id = ?";
$stmtUser = $conn->prepare($sqlUser);
$stmtUser->bind_param("i", $userId);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();
$userData = $resultUser->fetch_assoc();
$stmtUser->close();

// Construir URL da foto
$fotoPerfilUrl = null;
if (!empty($userData['foto_perfil'])) {
    if (preg_match('/^https?:\/\//', $userData['foto_perfil'])) {
        $fotoPerfilUrl = $userData['foto_perfil'];
    } else {
        $fotoPerfilUrl = $baseApiUrl . '/' . ltrim($userData['foto_perfil'], '/');
    }
}

// Formatar resposta
$utilizador = [
    'id_utilizador' => (int)$userData['id'],
    'nome' => $userData['nome'],
    'idade' => $userData['idade'] ? (int)$userData['idade'] : null,
    'genero' => $userData['genero'],
    'email' => $userData['email'],
    'tipo' => $userData['tipo'],
    'pontos' => (int)$userData['pontos'],
    'foto_perfil' => $fotoPerfilUrl,
    'telefone' => $userData['telefone'],
    'morada' => $userData['morada'],
    'data_nascimento' => $userData['data_nascimento'],
    'google_id' => $userData['google_id'],
    'data_criacao' => $userData['data_criacao']
];

// LOG
logActivity("Novo registo via Google", [
    'user_id' => $userId,
    'nome' => $nome,
    'email' => $email,
    'tipo' => $tipo,
    'google_id' => $google_id
]);

// Gerar e guardar token de autenticação
$authToken = null;
$hasAuthToken = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'auth_token'");
if ($hasAuthToken && $hasAuthToken->num_rows > 0) {
    $authToken = generateAuthToken();
    saveAuthToken($conn, $userId, $authToken);
}

sendSuccess(
    [
        'utilizador' => $utilizador,
        'token' => $authToken
    ],
    "Conta criada com sucesso via Google! Bem-vindo(a) ao Conecta-te.",
    201
);
?>
