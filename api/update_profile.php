<?php
/**
 * ========================================
 * CONECTA-TE API - Atualizar Perfil
 * ========================================
 * Endpoint: update_profile.php
 * Método: PUT
 * Descrição: Atualizar informações do perfil do utilizador
 */

require_once 'api_config.php';

// Verificar se é método PUT
requirePut();

// Verificar autenticação: cada pessoa só altera o próprio perfil
$authUser = requireAuth($conn);
$idUtilizador = (int)$authUser['id'];

// Obter dados JSON
$data = getJsonInput();

// ============================================
// VERIFICAR SE UTILIZADOR EXISTE
// ============================================

$sqlCheck = "SELECT id FROM utilizadores WHERE id = ?";
$stmtCheck = $conn->prepare($sqlCheck);

if (!$stmtCheck) {
    sendError("Erro ao verificar utilizador", 500);
}

$stmtCheck->bind_param("i", $idUtilizador);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows === 0) {
    $stmtCheck->close();
    sendError("Utilizador não encontrado", 404);
}

$stmtCheck->close();

// ============================================
// PREPARAR CAMPOS PARA ATUALIZAÇÃO
// ============================================

$updateFields = [];
$params = [];
$types = "";

// Nome
if (isset($data['nome']) && !empty(trim($data['nome']))) {
    $updateFields[] = "nome = ?";
    $params[] = sanitize($data['nome']);
    $types .= "s";
}

// Idade
if (isset($data['idade'])) {
    $idade = (int)$data['idade'];
    if ($idade < 13 || $idade > 120) {
        sendError("A idade deve estar entre 13 e 120 anos", 400);
    }
    $updateFields[] = "idade = ?";
    $params[] = $idade;
    $types .= "i";
}

// Género
if (isset($data['genero'])) {
    $genero = sanitize($data['genero']);
    $generosValidos = ['feminino', 'masculino', 'outro', 'prefiro_nao_dizer'];
    
    if (!in_array($genero, $generosValidos)) {
        sendError("Género inválido. Use: " . implode(', ', $generosValidos), 400);
    }
    
    $updateFields[] = "genero = ?";
    $params[] = $genero;
    $types .= "s";
}

// Email (opcional)
if (isset($data['email']) && !empty(trim($data['email']))) {
    validateEmail($data['email']);
    
    // Verificar se email já existe (exceto o próprio utilizador)
    $sqlCheckEmail = "SELECT id FROM utilizadores WHERE email = ? AND id != ?";
    $stmtCheckEmail = $conn->prepare($sqlCheckEmail);
    $email = sanitize($data['email']);
    $stmtCheckEmail->bind_param("si", $email, $idUtilizador);
    $stmtCheckEmail->execute();
    $resultEmail = $stmtCheckEmail->get_result();
    
    if ($resultEmail->num_rows > 0) {
        $stmtCheckEmail->close();
        sendError("Email já está em uso", 409);
    }
    $stmtCheckEmail->close();
    
    $updateFields[] = "email = ?";
    $params[] = $email;
    $types .= "s";
}

// Telefone
if (isset($data['telefone'])) {
    $updateFields[] = "telefone = ?";
    $params[] = sanitize($data['telefone']);
    $types .= "s";
}

// Morada
if (isset($data['morada'])) {
    $updateFields[] = "morada = ?";
    $params[] = sanitize($data['morada']);
    $types .= "s";
}

// Data de Nascimento
if (isset($data['data_nascimento'])) {
    $updateFields[] = "data_nascimento = ?";
    $params[] = sanitize($data['data_nascimento']);
    $types .= "s";
}

// Verificar se há campos para atualizar
if (empty($updateFields)) {
    sendError("Nenhum campo para atualizar foi fornecido", 400);
}

// ============================================
// EXECUTAR ATUALIZAÇÃO
// ============================================

// Adicionar ID do utilizador aos parâmetros
$params[] = $idUtilizador;
$types .= "i";

$sqlUpdate = "UPDATE utilizadores SET " . implode(", ", $updateFields) . " WHERE id = ?";
$stmtUpdate = $conn->prepare($sqlUpdate);

if (!$stmtUpdate) {
    logError("Erro ao preparar atualização de perfil", ['error' => $conn->error]);
    sendError("Erro ao atualizar perfil", 500);
}

$stmtUpdate->bind_param($types, ...$params);

if (!$stmtUpdate->execute()) {
    $stmtUpdate->close();
    logError("Erro ao executar atualização de perfil", ['error' => $conn->error]);
    sendError("Erro ao atualizar perfil", 500);
}

$stmtUpdate->close();

// ============================================
// BUSCAR DADOS ATUALIZADOS
// ============================================

$sqlUser = "SELECT id, nome, idade, genero, email, tipo, pontos, telefone, morada, data_nascimento, data_criacao 
            FROM utilizadores WHERE id = ?";
$stmtUser = $conn->prepare($sqlUser);
$stmtUser->bind_param("i", $idUtilizador);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();
$userData = $resultUser->fetch_assoc();
$stmtUser->close();

// Formatar dados do utilizador
$utilizador = [
    'id' => (int)$userData['id'],
    'nome' => $userData['nome'],
    'idade' => $userData['idade'] ? (int)$userData['idade'] : null,
    'genero' => $userData['genero'],
    'email' => $userData['email'],
    'tipo' => $userData['tipo'],
    'pontos' => (int)$userData['pontos'],
    'telefone' => $userData['telefone'],
    'morada' => $userData['morada'],
    'data_nascimento' => $userData['data_nascimento'],
    'data_criacao' => $userData['data_criacao']
];

// ============================================
// LOG DE ATIVIDADE
// ============================================

logActivity("Perfil atualizado", [
    'user_id' => $idUtilizador,
    'campos_atualizados' => $updateFields
]);

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess(
    $utilizador,
    "Perfil atualizado com sucesso",
    200
);

?>