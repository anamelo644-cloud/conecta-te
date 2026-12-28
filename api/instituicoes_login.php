<?php
/**
 * ========================================
 * CONECTA-TE API - Login de Instituição
 * ========================================
 * Endpoint: instituicoes_login.php
 * Método: POST
 * Descrição: Autentica instituição e retorna dados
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

// Campos obrigatórios
$requiredFields = ['email', 'password'];

foreach ($requiredFields as $field) {
    if (!isset($data[$field]) || trim($data[$field]) === '') {
        sendError("Campo obrigatório em falta: " . $field, 400);
    }
}

$email = sanitize($data['email']);
$password = $data['password'];

// Validar email
validateEmail($email);

// ============================================
// BUSCAR INSTITUIÇÃO NA BD
// ============================================

$sql = "SELECT 
    id,
    nome,
    email,
    password,
    telefone,
    descricao,
    tipo_instituicao,
    areas_atuacao,
    nome_responsavel,
    email_responsavel,
    telefone_responsavel,
    nif,
    morada,
    website,
    logo,
    ativo,
    motivo_rejeicao,
    criado_em
FROM instituicoes 
WHERE email = ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError("Erro interno do servidor", 500);
}

$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

// Verificar se instituição existe
if ($result->num_rows === 0) {
    $stmt->close();
    sendError("Email ou password incorretos", 401);
}

$instituicao = $result->fetch_assoc();
$stmt->close();

// ============================================
// VERIFICAR PASSWORD
// ============================================

if (!verifyPassword($password, $instituicao['password'])) {
    sendError("Email ou password incorretos", 401);
}

// ============================================
// VERIFICAR SE ESTÁ ATIVA
// ============================================

if (!$instituicao['ativo']) {
    // Verificar se foi rejeitada
    if ($instituicao['motivo_rejeicao']) {
        sendError("Registo rejeitado. Motivo: " . $instituicao['motivo_rejeicao'], 403);
    }
    
    sendError("Conta pendente de aprovação. Aguarde a validação do administrador.", 403);
}

// ============================================
// PREPARAR DADOS DE RESPOSTA
// ============================================

// Remover password do resultado
unset($instituicao['password']);
unset($instituicao['motivo_rejeicao']);

// Decodificar areas_atuacao (JSON)
if ($instituicao['areas_atuacao']) {
    $instituicao['areas_atuacao'] = json_decode($instituicao['areas_atuacao'], true);
}

// ============================================
// GERAR TOKEN DE AUTENTICAÇÃO
// ============================================

$authToken = generateAuthToken();
saveInstituicaoAuthToken($conn, $instituicao['id'], $authToken);

// ============================================
// RESPOSTA DE SUCESSO
// ============================================

sendSuccess([
    'instituicao' => $instituicao,
    'token' => $authToken,
    'mensagem' => 'Login efetuado com sucesso!'
]);

?>