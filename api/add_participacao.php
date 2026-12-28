<?php
/**
 * ========================================
 * CONECTA-TE API - Adicionar Participação
 * ========================================
 * Endpoint: add_participacao.php
 * Método: POST
 * Descrição: Inscreve utilizador em evento e adiciona pontos
 */

require_once 'api_config.php';

// Apenas aceitar método POST
requirePost();

// Autenticação por token
$authUser = requireAuth($conn);

// ============================================
// 1. OBTER E VALIDAR DADOS DO PEDIDO
// ============================================

$data = getJsonInput();

// Campos obrigatórios
$requiredFields = ['id_evento'];
validateRequired($data, $requiredFields);

// ID do utilizador vem do token (seguro)
$id_utilizador = (int)$authUser['id'];
$id_evento = (int)$data['id_evento'];

// ============================================
// 2. VALIDAÇÕES DE DADOS
// ============================================

if ($id_evento <= 0) {
    sendError("ID de evento inválido", 400);
}

// ============================================
// 3. VERIFICAR SE UTILIZADOR EXISTE
// ============================================

$sqlUser = "SELECT id, nome, tipo, pontos FROM utilizadores WHERE id = ?";
$stmtUser = $conn->prepare($sqlUser);

if (!$stmtUser) {
    logError("Erro ao preparar verificação de utilizador", ['error' => $conn->error]);
    sendError("Erro ao processar participação", 500);
}

$stmtUser->bind_param("i", $id_utilizador);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();

if ($resultUser->num_rows === 0) {
    $stmtUser->close();
    sendError("Utilizador não encontrado", 404);
}

$utilizador = $resultUser->fetch_assoc();
$stmtUser->close();

// ============================================
// 4. VERIFICAR SE EVENTO EXISTE
// ============================================

$sqlEvento = "SELECT id, nome, data, tipo FROM eventos WHERE id = ?";
$stmtEvento = $conn->prepare($sqlEvento);

if (!$stmtEvento) {
    logError("Erro ao preparar verificação de evento", ['error' => $conn->error]);
    sendError("Erro ao processar participação", 500);
}

$stmtEvento->bind_param("i", $id_evento);
$stmtEvento->execute();
$resultEvento = $stmtEvento->get_result();

if ($resultEvento->num_rows === 0) {
    $stmtEvento->close();
    sendError("Evento não encontrado", 404);
}

$evento = $resultEvento->fetch_assoc();
$stmtEvento->close();

// ============================================
// 5. VERIFICAR SE JÁ ESTÁ INSCRITO
// ============================================

$sqlCheck = "SELECT id FROM participacoes WHERE id_utilizador = ? AND id_evento = ?";
$stmtCheck = $conn->prepare($sqlCheck);

if (!$stmtCheck) {
    logError("Erro ao verificar participação existente", ['error' => $conn->error]);
    sendError("Erro ao processar participação", 500);
}

$stmtCheck->bind_param("ii", $id_utilizador, $id_evento);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows > 0) {
    $stmtCheck->close();
    sendError("Já está inscrito neste evento", 409); // 409 Conflict
}

$stmtCheck->close();

// ============================================
// 6. VERIFICAR SE EVENTO JÁ PASSOU
// ============================================

if (!empty($evento['data']) && strtotime($evento['data']) < strtotime('today')) {
    sendError("Este evento já decorreu. Não é possível inscrever-se.", 400);
}

// ============================================
// 7. INSERIR PARTICIPAÇÃO
// ============================================

$sqlInsert = "INSERT INTO participacoes (id_utilizador, id_evento, data_insercao) 
              VALUES (?, ?, NOW())";

$stmtInsert = $conn->prepare($sqlInsert);

if (!$stmtInsert) {
    logError("Erro ao preparar inserção de participação", ['error' => $conn->error]);
    sendError("Erro ao processar participação", 500);
}

$stmtInsert->bind_param("ii", $id_utilizador, $id_evento);

if (!$stmtInsert->execute()) {
    logError("Erro ao inserir participação", [
        'id_utilizador' => $id_utilizador,
        'id_evento' => $id_evento,
        'error' => $stmtInsert->error
    ]);
    $stmtInsert->close();
    sendError("Erro ao adicionar participação", 500);
}

$participacao_id = $stmtInsert->insert_id;
$stmtInsert->close();

// ============================================
// 8. ADICIONAR PONTOS AO UTILIZADOR
// ============================================

$pontosGanhos = PONTOS_POR_PARTICIPACAO; // 10 pontos (definido no api_config.php)
$novosPontos = $utilizador['pontos'] + $pontosGanhos;

$sqlUpdatePontos = "UPDATE utilizadores SET pontos = ? WHERE id = ?";
$stmtUpdatePontos = $conn->prepare($sqlUpdatePontos);

if (!$stmtUpdatePontos) {
    logError("Erro ao preparar atualização de pontos", ['error' => $conn->error]);
    // Não enviamos erro aqui pois a participação já foi criada
}

$stmtUpdatePontos->bind_param("ii", $novosPontos, $id_utilizador);
$stmtUpdatePontos->execute();
$stmtUpdatePontos->close();

// ============================================
// 9. REGISTAR ATIVIDADE
// ============================================

logActivity("PARTICIPACAO_ADICIONADA", [
    'id_participacao' => $participacao_id,
    'id_utilizador' => $id_utilizador,
    'id_evento' => $id_evento,
    'pontos_ganhos' => $pontosGanhos,
    'novos_pontos_totais' => $novosPontos
]);

// ============================================
// 10. BUSCAR TOTAL DE PARTICIPANTES DO EVENTO
// ============================================

$sqlTotal = "SELECT COUNT(*) as total FROM participacoes WHERE id_evento = ?";
$stmtTotal = $conn->prepare($sqlTotal);
$stmtTotal->bind_param("i", $id_evento);
$stmtTotal->execute();
$resultTotal = $stmtTotal->get_result();
$totalParticipantes = $resultTotal->fetch_assoc()['total'];
$stmtTotal->close();

// ============================================
// 11. ENVIAR RESPOSTA DE SUCESSO
// ============================================

$responseData = [
    'participacao' => [
        'id' => (int)$participacao_id,
        'id_utilizador' => $id_utilizador,
        'id_evento' => $id_evento,
        'data_insercao' => date('Y-m-d H:i:s')
    ],
    'evento' => [
        'id' => (int)$evento['id'],
        'nome' => $evento['nome'],
        'tipo' => $evento['tipo'],
        'data' => $evento['data'],
        'total_participantes' => (int)$totalParticipantes
    ],
    'pontos' => [
        'ganhos' => $pontosGanhos,
        'total_atual' => $novosPontos,
        'anterior' => (int)$utilizador['pontos']
    ],
    'utilizador' => [
        'id' => (int)$utilizador['id'],
        'nome' => $utilizador['nome']
    ]
];

sendSuccess(
    $responseData,
    "Participação confirmada! Ganhou {$pontosGanhos} pontos. 🎉",
    201 // 201 Created
);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>