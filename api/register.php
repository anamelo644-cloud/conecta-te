<?php
/**
 * ========================================
 * CONECTA-TE API - Registo COM FOTO
 * ========================================
 */

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

requirePost();

$data = getJsonInput();

// Campos obrigatórios
$requiredFields = ['nome', 'idade', 'genero', 'email', 'password', 'tipo'];
validateRequired($data, $requiredFields);

// Extrair e sanitizar dados
$nome = sanitize($data['nome']);
$idade = (int)$data['idade'];
$genero = sanitize($data['genero']);
$email = sanitize($data['email']);
$password = $data['password'];
$tipo = sanitize($data['tipo']);
$fotoPerfil = isset($data['foto_perfil']) ? sanitize($data['foto_perfil']) : null;
$telefone = isset($data['telefone']) ? sanitize($data['telefone']) : null;
$morada = isset($data['morada']) ? sanitize($data['morada']) : null;
$dataNascimento = isset($data['data_nascimento']) ? sanitize($data['data_nascimento']) : null;

// ============================================
// VALIDAÇÕES
// ============================================

validateEmail($email);
validateTipoUtilizador($tipo);
validatePassword($password, 6);

if ($idade < 16 || $idade > 100) {
    sendError("A idade deve estar entre 16 e 100 anos", 400);
}

$generosValidos = ['feminino', 'masculino', 'outro', 'prefiro_nao_dizer'];
if (!in_array($genero, $generosValidos)) {
    sendError("Género inválido. Use: " . implode(', ', $generosValidos), 400);
}

if (userExists($conn, $email)) {
    // Verificar se a conta existente ainda não foi verificada — se sim, eliminar e permitir novo registo
    $colCheck = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
    $colExists = $colCheck && $colCheck->num_rows > 0;

    if ($colExists) {
        $stmtCheck = $conn->prepare("SELECT id, email_verificado FROM utilizadores WHERE email = ? LIMIT 1");
        $stmtCheck->bind_param("s", $email);
        $stmtCheck->execute();
        $rowCheck = $stmtCheck->get_result()->fetch_assoc();
        $stmtCheck->close();

        if ($rowCheck && (int)$rowCheck['email_verificado'] === 0) {
            // Conta não verificada — eliminar e permitir novo registo
            $oldId = (int)$rowCheck['id'];
            $conn->query("DELETE FROM email_verificacao WHERE id_utilizador = $oldId");
            $conn->query("DELETE FROM utilizadores WHERE id = $oldId AND email_verificado = 0");
        } else {
            sendError("Email já registado", 409);
        }
    } else {
        sendError("Email já registado", 409);
    }
}

// ============================================
// CRIAR CONTA (COM FOTO)
// ============================================

$hashedPassword = hashPassword($password);

// 📷 Query com foto_perfil
$sql = "INSERT INTO utilizadores (nome, idade, genero, email, password, tipo, foto_perfil, telefone, morada, data_nascimento, pontos, data_criacao, email_verificado)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, NOW(), 0)";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar statement de registo", ['error' => $conn->error]);
    sendError("Erro ao criar conta. Tente novamente.", 500);
}

$stmt->bind_param("sissssssss", $nome, $idade, $genero, $email, $hashedPassword, $tipo, $fotoPerfil, $telefone, $morada, $dataNascimento);

if (!$stmt->execute()) {
    $stmt->close();
    logError("Erro ao executar registo", ['error' => $conn->error, 'email' => $email]);
    sendError("Erro ao criar conta. Tente novamente.", 500);
}

$userId = $conn->insert_id;
$stmt->close();

// Fallback: se insert_id retorna 0, buscar o ID pelo email
if ($userId === 0) {
    $stmtId = $conn->prepare("SELECT id FROM utilizadores WHERE email = ? ORDER BY id DESC LIMIT 1");
    $stmtId->bind_param("s", $email);
    $stmtId->execute();
    $resultId = $stmtId->get_result();
    if ($row = $resultId->fetch_assoc()) {
        $userId = (int)$row['id'];
    }
    $stmtId->close();
}

// ============================================
// BUSCAR DADOS COMPLETOS (COM FOTO)
// ============================================

$sqlUser = "SELECT id, nome, idade, genero, email, tipo, pontos, foto_perfil, telefone, morada, data_nascimento, data_criacao
            FROM utilizadores WHERE id = ?";
$stmtUser = $conn->prepare($sqlUser);
$stmtUser->bind_param("i", $userId);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();
$userData = $resultUser->fetch_assoc();
$stmtUser->close();

// 📷 Construir URL da foto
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
    'id' => (int)$userData['id'],
    'nome' => $userData['nome'],
    'idade' => (int)$userData['idade'],
    'genero' => $userData['genero'],
    'email' => $userData['email'],
    'tipo' => $userData['tipo'],
    'pontos' => (int)$userData['pontos'],
    'telefone' => $userData['telefone'],
    'morada' => $userData['morada'],
    'data_nascimento' => $userData['data_nascimento'],
    'foto_perfil' => $fotoPerfilUrl,
    'data_criacao' => $userData['data_criacao']
];

// LOG
logActivity("Novo registo", [
    'user_id' => $userId,
    'nome' => $nome,
    'email' => $email,
    'tipo' => $tipo,
    'tem_foto' => !empty($fotoPerfilUrl) ? 'sim' : 'nao'
]);

// DEBUG
error_log("📷 REGISTER - Foto recebida: " . ($fotoPerfil ?? 'NULL'));
error_log("📷 REGISTER - Foto URL final: " . ($fotoPerfilUrl ?? 'NULL'));

// Gerar e guardar token de autenticação (se colunas existirem)
$token = null;
try {
    $hasAuthToken = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'auth_token'");
    $hasTokenExpiry = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'token_expiry'");
    if ($hasAuthToken && $hasAuthToken->num_rows > 0 && $hasTokenExpiry && $hasTokenExpiry->num_rows > 0) {
        $token = generateAuthToken();
        saveAuthToken($conn, $userId, $token);
    }
} catch (\Throwable $e) {
    error_log("Erro ao gerar token no registo: " . $e->getMessage());
}

// Notificação ao admin enviada apenas após verificação de email (em verify_email.php)

sendSuccess(
    [
        'utilizador' => $utilizador,
        'token' => $token
    ],
    "Conta criada com sucesso! Bem-vindo(a) ao Conecta-te.",
    201
);
?>