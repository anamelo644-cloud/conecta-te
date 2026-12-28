<?php
/**
 * ========================================
 * CONECTA-TE API - Registo de Instituição
 * ========================================
 * Endpoint: instituicoes_register.php
 * Método: POST
 * Descrição: Regista nova instituição (fica pendente aprovação)
 */

require_once 'api_config.php';

// Verificar método HTTP
if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

// ============================================
// OBTER E VALIDAR DADOS
// ============================================

$data = getJsonInput();

// Campos obrigatórios - Validação manual para lidar com arrays
$requiredFields = [
    'nome',
    'email',
    'password',
    'telefone',
    'descricao',
    'tipo_instituicao',
    'areas_atuacao',
    'nome_responsavel'
];

$missing = [];
foreach ($requiredFields as $field) {
    if (!isset($data[$field])) {
        $missing[] = $field;
    } elseif ($field === 'areas_atuacao') {
        if (empty($data[$field])) {
            $missing[] = $field;
        }
    } elseif (is_string($data[$field]) && trim($data[$field]) === '') {
        $missing[] = $field;
    }
}

if (!empty($missing)) {
    sendError("Campos obrigatórios em falta: " . implode(', ', $missing), 400);
}

// Extrair dados
$nome = sanitize($data['nome']);
$email = sanitize($data['email']);
$password = $data['password'];
$telefone = sanitize($data['telefone']);
$descricao = sanitize($data['descricao']);
$tipo_instituicao = sanitize($data['tipo_instituicao']);
$areas_atuacao = $data['areas_atuacao']; // Array ou string JSON
$nome_responsavel = sanitize($data['nome_responsavel']);

// Campos opcionais
$nif = isset($data['nif']) ? sanitize($data['nif']) : null;
$morada = isset($data['morada']) ? sanitize($data['morada']) : null;
$website = isset($data['website']) ? sanitize($data['website']) : null;
$logo = isset($data['logo']) ? sanitize($data['logo']) : null;
$email_responsavel = isset($data['email_responsavel']) ? sanitize($data['email_responsavel']) : null;
$telefone_responsavel = isset($data['telefone_responsavel']) ? sanitize($data['telefone_responsavel']) : null;
$fcm_token = isset($data['fcm_token']) ? $data['fcm_token'] : null;
$fcm_platform = isset($data['fcm_platform']) ? $data['fcm_platform'] : null;

// ============================================
// VALIDAÇÕES
// ============================================

// Validar email
validateEmail($email);

// Validar senha
validatePassword($password, 6);

// Validar tipo de instituição (aceita valores predefinidos ou texto custom)
if (strlen($tipo_instituicao) < 2 || strlen($tipo_instituicao) > 100) {
    sendError("Tipo de instituição inválido", 400);
}

// Processar áreas de atuação (converter para JSON se necessário)
if (is_array($areas_atuacao)) {
    $areas_atuacao_json = json_encode($areas_atuacao, JSON_UNESCAPED_UNICODE);
} elseif (is_string($areas_atuacao)) {
    // Verificar se já é JSON válido
    $test_decode = json_decode($areas_atuacao);
    if (json_last_error() !== JSON_ERROR_NONE) {
        sendError("Formato de áreas de atuação inválido", 400);
    }
    $areas_atuacao_json = $areas_atuacao;
} else {
    sendError("Áreas de atuação devem ser array ou JSON", 400);
}

// Verificar se email já existe
$sqlCheckEmail = "SELECT id FROM instituicoes WHERE email = ?";
$stmtCheck = $conn->prepare($sqlCheckEmail);

if (!$stmtCheck) {
    sendError("Erro interno do servidor", 500);
}

$stmtCheck->bind_param("s", $email);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows > 0) {
    $stmtCheck->close();
    sendError("Email já registado", 409);
}

$stmtCheck->close();

// Verificar se NIF já existe (se fornecido)
if ($nif !== null) {
    $sqlCheckNif = "SELECT id FROM instituicoes WHERE nif = ?";
    $stmtCheckNif = $conn->prepare($sqlCheckNif);
    
    if (!$stmtCheckNif) {
        sendError("Erro interno do servidor", 500);
    }
    
    $stmtCheckNif->bind_param("s", $nif);
    $stmtCheckNif->execute();
    $resultCheckNif = $stmtCheckNif->get_result();
    
    if ($resultCheckNif->num_rows > 0) {
        $stmtCheckNif->close();
        sendError("NIF já registado", 409);
    }
    
    $stmtCheckNif->close();
}

// ============================================
// CRIAR HASH DA PASSWORD
// ============================================

$password_hash = hashPassword($password);

// ============================================
// INSERIR INSTITUIÇÃO NA BD
// ============================================

// Verificar se tabela tem colunas FCM
$hasFcmColumns = false;
$checkFcm = $conn->query("SHOW COLUMNS FROM instituicoes LIKE 'fcm_token'");
if ($checkFcm && $checkFcm->num_rows > 0) {
    $hasFcmColumns = true;
}

if ($hasFcmColumns) {
    $sql = "INSERT INTO instituicoes (
        nome, email, password, telefone, descricao, tipo_instituicao,
        areas_atuacao, nome_responsavel, email_responsavel, telefone_responsavel,
        nif, morada, website, logo, ativo, fcm_token, fcm_platform, fcm_updated_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, FALSE, ?, ?, " . ($fcm_token ? "NOW()" : "NULL") . ")";
} else {
    $sql = "INSERT INTO instituicoes (
        nome, email, password, telefone, descricao, tipo_instituicao,
        areas_atuacao, nome_responsavel, email_responsavel, telefone_responsavel,
        nif, morada, website, logo, ativo
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, FALSE)";
}

try {
    $stmt = $conn->prepare($sql);
} catch (\Throwable $e) {
    sendError("Erro ao preparar query: " . $e->getMessage(), 500);
}

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

if ($hasFcmColumns) {
    $stmt->bind_param(
        "ssssssssssssssss",
        $nome, $email, $password_hash, $telefone, $descricao, $tipo_instituicao,
        $areas_atuacao_json, $nome_responsavel, $email_responsavel, $telefone_responsavel,
        $nif, $morada, $website, $logo, $fcm_token, $fcm_platform
    );
} else {
    $stmt->bind_param(
        "ssssssssssssss",
        $nome, $email, $password_hash, $telefone, $descricao, $tipo_instituicao,
        $areas_atuacao_json, $nome_responsavel, $email_responsavel, $telefone_responsavel,
        $nif, $morada, $website, $logo
    );
}

try {
    if (!$stmt->execute()) {
        $stmt->close();
        sendError("Erro ao registar instituição: " . $stmt->error, 500);
    }
} catch (\Throwable $e) {
    $stmt->close();
    sendError("Erro ao registar instituição: " . $e->getMessage(), 500);
}

$instituicao_id = $conn->insert_id;
$stmt->close();

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

// Enviar resposta ao cliente ANTES da notificação email
// para evitar que falhas no email bloqueiem o registo
$responseData = [
    'id' => $instituicao_id,
    'nome' => $nome,
    'email' => $email,
    'mensagem' => 'Registo submetido com sucesso! Aguarde aprovação do administrador.'
];

http_response_code(201);
echo json_encode([
    "success" => true,
    "message" => "Instituição registada com sucesso",
    "data" => $responseData,
    "timestamp" => date('Y-m-d H:i:s')
], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

// Flush response to client
if (function_exists('fastcgi_finish_request')) {
    fastcgi_finish_request();
} else {
    if (ob_get_level() > 0) ob_end_flush();
    flush();
}

// Notificar admin por email (após enviar resposta ao cliente)
try {
    require_once __DIR__ . '/admin_email_notify.php';
    notifyAdminNovaInstituicao($conn, $nome, $email, $tipo_instituicao);
} catch (\Throwable $e) {
    error_log("Erro ao notificar admin (instituicao): " . $e->getMessage());
}

exit();

?>