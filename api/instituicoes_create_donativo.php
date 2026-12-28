<?php

require_once 'api_config.php';

requirePost();

// Autenticação por token
$authInst = requireInstituicaoAuth($conn);

$data = getJsonInput();

// ID da instituição vem do token (seguro)
$instituicao_id = (int)$authInst['id'];

// Verificar que a instituição existe e está ativa
$stmtCheck = $conn->prepare("SELECT id, nome FROM instituicoes WHERE id = ? AND ativo = 1");
$stmtCheck->bind_param("i", $instituicao_id);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows === 0) {
    $stmtCheck->close();
    sendError('Instituição não encontrada ou não ativa', 403);
}

$instituicao = $resultCheck->fetch_assoc();
$stmtCheck->close();

// Campos obrigatórios
$nome = isset($data['nome']) ? sanitize($data['nome']) : null;
$descricao = isset($data['descricao']) ? sanitize($data['descricao']) : null;
$localizacao = isset($data['localizacao']) ? sanitize($data['localizacao']) : null;

if (empty($nome) || empty($descricao)) {
    sendError('Campos obrigatorios: nome, descricao', 400);
}

// Localizacao é opcional
if (empty($localizacao)) {
    $localizacao = '';
}

// Campos opcionais
$descricao_curta = isset($data['descricao_curta']) ? sanitize($data['descricao_curta']) : substr($descricao, 0, 150);
$organizacao = isset($data['organizacao']) ? sanitize($data['organizacao']) : $instituicao['nome'];
$tipo = !empty($data['tipo']) ? sanitize($data['tipo']) : 'geral';
$categoria = isset($data['categoria']) ? sanitize($data['categoria']) : null;
$imagem_url = isset($data['imagem_url']) ? sanitize($data['imagem_url']) : null;
$itens_precisos = isset($data['itens_precisos']) ? sanitize($data['itens_precisos']) : null;
$como_doar = isset($data['como_doar']) ? sanitize($data['como_doar']) : null;
$horario_recepcao = isset($data['horario_recepcao']) ? sanitize($data['horario_recepcao']) : null;
$contacto_email = isset($data['contacto_email']) ? sanitize($data['contacto_email']) : null;
$contacto_telefone = isset($data['contacto_telefone']) ? sanitize($data['contacto_telefone']) : null;
$website = isset($data['website']) ? sanitize($data['website']) : null;

// Inserir donativo com status pendente
$sql = "INSERT INTO donativos (
    instituicao_id, nome, descricao, descricao_curta, organizacao, localizacao,
    tipo, categoria, estado, status, imagem_url, itens_precisos, como_doar,
    horario_recepcao, contacto_email, contacto_telefone, website
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'ativo', 'pendente', ?, ?, ?, ?, ?, ?, ?)";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError('Erro interno do servidor', 500);
}

$stmt->bind_param(
    "issssssssssssss",
    $instituicao_id, $nome, $descricao, $descricao_curta, $organizacao, $localizacao,
    $tipo, $categoria, $imagem_url, $itens_precisos, $como_doar,
    $horario_recepcao, $contacto_email, $contacto_telefone, $website
);

if ($stmt->execute()) {
    $donativo_id = $conn->insert_id;
    $stmt->close();

    logActivity('DONATIVO_CRIADO', [
        'donativo_id' => $donativo_id,
        'instituicao_id' => $instituicao_id,
        'nome' => $nome
    ]);

    // Notificar admin por email
    try {
        require_once __DIR__ . '/admin_email_notify.php';
        notifyAdminNovoConteudo($conn, 'donativo', $nome, $instituicao['nome']);
    } catch (\Throwable $e) {
        error_log("Erro ao notificar admin: " . $e->getMessage());
    }

    sendSuccess([
        'id' => $donativo_id,
        'mensagem' => 'Donativo criado com sucesso! Aguarde aprovacao do administrador.'
    ], 'Donativo criado com sucesso', 201);
} else {
    $stmt->close();
    sendError('Erro ao criar donativo', 500);
}

$conn->close();
?>
