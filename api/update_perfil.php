<?php
/**
 * CONECTA-TE API - Atualizar Perfil
 */

require_once 'api_config.php';

requirePost();

// Autenticação por token
$authUser = requireAuth($conn);

$data = getJsonInput();

// Usar ID do utilizador autenticado
$id_utilizador = (int)$authUser['id'];

// Verificar se utilizador existe
$sqlUser = "SELECT id, nome, email, password, tipo FROM utilizadores WHERE id = ?";
$stmtUser = $conn->prepare($sqlUser);
$stmtUser->bind_param("i", $id_utilizador);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();

if ($resultUser->num_rows === 0) {
    $stmtUser->close();
    sendError("Utilizador não encontrado", 404);
}

$utilizador = $resultUser->fetch_assoc();
$stmtUser->close();

// Preparar campos para atualização
$camposAtualizar = [];
$valoresAtualizar = [];
$types = "";

if (isset($data['nome'])) {
    $nome = sanitize($data['nome']);
    
    if (strlen($nome) < 3 || strlen($nome) > 100) {
        sendError("O nome deve ter entre 3 e 100 caracteres", 400);
    }
    
    $camposAtualizar[] = "nome = ?";
    $valoresAtualizar[] = $nome;
    $types .= "s";
}

if (isset($data['telefone'])) {
    $telefone = sanitize($data['telefone']);
    
    if ($telefone === '' || strtolower($telefone) === 'null') {
        $telefone = null;
    }
    
    $camposAtualizar[] = "telefone = ?";
    $valoresAtualizar[] = $telefone;
    $types .= "s";
}

if (isset($data['morada'])) {
    $morada = sanitize($data['morada']);
    
    if ($morada === '' || strtolower($morada) === 'null') {
        $morada = null;
    }
    
    $camposAtualizar[] = "morada = ?";
    $valoresAtualizar[] = $morada;
    $types .= "s";
}

if (isset($data['data_nascimento'])) {
    $dataNascimento = sanitize($data['data_nascimento']);
    
    if ($dataNascimento !== null && $dataNascimento !== '' && !preg_match('/^\d{4}-\d{2}-\d{2}$/', $dataNascimento)) {
        sendError("Formato de data inválido. Use YYYY-MM-DD", 400);
    }
    
    if ($dataNascimento === '' || strtolower($dataNascimento) === 'null') {
        $dataNascimento = null;
    }
    
    if ($dataNascimento !== null && strtotime($dataNascimento) > time()) {
        sendError("Data de nascimento não pode ser no futuro", 400);
    }
    
    $camposAtualizar[] = "data_nascimento = ?";
    $valoresAtualizar[] = $dataNascimento;
    $types .= "s";
}

if (isset($data['password'])) {
    if (!isset($data['password_atual'])) {
        sendError("Para alterar a password, é necessário fornecer a password atual", 400);
    }
    
    $passwordAtual = $data['password_atual'];
    $passwordNova = $data['password'];
    
    if (!verifyPassword($passwordAtual, $utilizador['password'])) {
        sendError("Password atual incorreta", 401);
    }
    
    validatePassword($passwordNova, 6);
    
    $passwordHash = hashPassword($passwordNova);
    
    $camposAtualizar[] = "password = ?";
    $valoresAtualizar[] = $passwordHash;
    $types .= "s";
}

if (empty($camposAtualizar)) {
    sendError("Nenhum campo fornecido para atualização", 400);
}

// Executar atualização
$sql = "UPDATE utilizadores SET " . implode(", ", $camposAtualizar) . " WHERE id = ?";
$valoresAtualizar[] = $id_utilizador;
$types .= "i";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar atualização de perfil", ['error' => $conn->error]);
    sendError("Erro ao atualizar perfil", 500);
}

$stmt->bind_param($types, ...$valoresAtualizar);

if (!$stmt->execute()) {
    logError("Erro ao executar atualização de perfil", ['error' => $stmt->error]);
    $stmt->close();
    sendError("Erro ao atualizar perfil. Tente novamente.", 500);
}

if ($stmt->affected_rows === 0) {
    $stmt->close();
    sendError("Nenhuma alteração foi realizada", 400);
}

$stmt->close();

// Buscar dados atualizados
$sqlAtualizado = "SELECT id, nome, email, tipo, pontos, telefone, morada, data_nascimento, data_criacao 
                  FROM utilizadores WHERE id = ?";

$stmtAtualizado = $conn->prepare($sqlAtualizado);
$stmtAtualizado->bind_param("i", $id_utilizador);
$stmtAtualizado->execute();
$resultAtualizado = $stmtAtualizado->get_result();
$dadosAtualizados = $resultAtualizado->fetch_assoc();
$stmtAtualizado->close();

logActivity("PERFIL_ATUALIZADO", [
    'id_utilizador' => $id_utilizador,
    'campos_alterados' => array_map(function($campo) {
        return explode(" = ", $campo)[0];
    }, $camposAtualizar)
]);

$userData = [
    'id' => (int)$dadosAtualizados['id'],
    'nome' => $dadosAtualizados['nome'],
    'email' => $dadosAtualizados['email'],
    'tipo' => $dadosAtualizados['tipo'],
    'pontos' => (int)$dadosAtualizados['pontos'],
    'telefone' => $dadosAtualizados['telefone'],
    'morada' => $dadosAtualizados['morada'],
    'data_nascimento' => $dadosAtualizados['data_nascimento'],
    'data_criacao' => $dadosAtualizados['data_criacao']
];

sendSuccess($userData, "Perfil atualizado com sucesso!", 200);
?>
