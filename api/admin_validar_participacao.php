<?php
/**
 * ========================================
 * CONECTA-TE API - Validar Participação (Admin)
 * ========================================
 * Endpoint: admin_validar_participacao.php
 * Método: POST
 * Descrição: Admin aprova ou rejeita participação
 */

if (session_status() === PHP_SESSION_NONE) { session_start(); }
require_once 'api_config.php';
require_once 'notification_helper.php';

requirePost();

// Validar sessão de admin
if (!isset($_SESSION['admin_id']) || empty($_SESSION['admin_id'])) {
    sendError("Sessão não autenticada. Faça login no painel admin.", 401);
}

// ============================================
// OBTER E VALIDAR DADOS
// ============================================

$data = getJsonInput();

validateRequired($data, ['participacao_id', 'acao']);

$participacao_id = (int)$data['participacao_id'];
$acao = sanitize($data['acao']); // 'aprovar' ou 'rejeitar'
$observacoes = isset($data['observacoes']) ? sanitize($data['observacoes']) : null;
$id_admin = (int)$_SESSION['admin_id'];

// Validações
if ($participacao_id <= 0) {
    sendError("ID de participação inválido", 400);
}

if (!in_array($acao, ['aprovar', 'rejeitar'])) {
    sendError("Ação inválida. Use 'aprovar' ou 'rejeitar'", 400);
}

// ============================================
// VERIFICAR SE PARTICIPAÇÃO EXISTE
// ============================================

// ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
$sqlCheck = "SELECT p.*, u.pontos as pontos_atuais_user
             FROM participacoes p
             INNER JOIN utilizadores u ON p.id_utilizador = u.id
             WHERE p.id = ?";

$stmtCheck = $conn->prepare($sqlCheck);

if (!$stmtCheck) {
    sendError("Erro interno do servidor", 500);
}

$stmtCheck->bind_param("i", $participacao_id);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows === 0) {
    $stmtCheck->close();
    sendError("Participação não encontrada", 404);
}

$participacao = $resultCheck->fetch_assoc();
$stmtCheck->close();

// Verificar se já foi validada
if ($participacao['estado'] !== 'pendente') {
    sendError(
        "Esta participação já foi validada anteriormente",
        400,
        ['status_atual' => $participacao['estado']]
    );
}

// ============================================
// INICIAR TRANSAÇÃO
// ============================================

$conn->begin_transaction();

try {
    $novo_estado = ($acao === 'aprovar') ? 'aprovada' : 'rejeitada';
    $pontos_a_atribuir = ($acao === 'aprovar') ? (int)$participacao['pontos_atribuir'] : 0;
    
   
    // ATUALIZAR PARTICIPAÇÃO
    $sqlUpdate = "UPDATE participacoes 
                  SET 
                      estado = ?,
                      data_validacao = NOW(),
                      id_admin_validador = ?,
                      observacoes_admin = ?
                  WHERE id = ?";
    
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        throw new Exception("Erro ao preparar update: " . $conn->error);
    }
    
    $stmtUpdate->bind_param("sisi", $novo_estado, $id_admin, $observacoes, $participacao_id);
    
    if (!$stmtUpdate->execute()) {
        throw new Exception("Erro ao executar update: " . $stmtUpdate->error);
    }
    
    $stmtUpdate->close();
    
    // SE APROVADA, ATRIBUIR PONTOS AO UTILIZADOR

    $novos_pontos_totais = (int)$participacao['pontos_atuais_user'];
    
    if ($acao === 'aprovar' && $pontos_a_atribuir > 0) {
        $sqlUpdatePontos = "UPDATE utilizadores 
                            SET pontos = pontos + ? 
                            WHERE id = ?";
        
        $stmtUpdatePontos = $conn->prepare($sqlUpdatePontos);
        
        if (!$stmtUpdatePontos) {
            throw new Exception("Erro ao preparar update de pontos: " . $conn->error);
        }
        
        $stmtUpdatePontos->bind_param("ii", $pontos_a_atribuir, $participacao['id_utilizador']);
        
        if (!$stmtUpdatePontos->execute()) {
            throw new Exception("Erro ao atribuir pontos: " . $stmtUpdatePontos->error);
        }
        
        $stmtUpdatePontos->close();
        
        $novos_pontos_totais += $pontos_a_atribuir;
    }

    // CONFIRMAR TRANSAÇÃO
    
    $conn->commit();
     // Log da atividade
    logActivity($acao === 'aprovar' ? "Participação aprovada" : "Participação rejeitada", [
        'id_participacao' => $participacao_id,
        'id_utilizador' => $participacao['id_utilizador'],
        'id_admin' => $id_admin,
        'pontos_atribuidos' => $pontos_a_atribuir,
        'novo_estado' => $novo_estado
    ]);

    // ============================================
    // ENVIAR NOTIFICAÇÃO PUSH AO UTILIZADOR
    // ============================================
    $nomeAtividade = $participacao['nome_atividade'] ?? 'atividade';

    if ($acao === 'aprovar') {
        notifyParticipacaoAprovada($conn, $participacao['id_utilizador'], $nomeAtividade, $pontos_a_atribuir);
    } else {
        notifyParticipacaoRejeitada($conn, $participacao['id_utilizador'], $nomeAtividade, $observacoes);
    }

    // ============================================
    // RESPOSTA DE SUCESSO
    // ============================================
    
    $message = ($acao === 'aprovar') 
        ? "Participação aprovada com sucesso! {$pontos_a_atribuir} pontos atribuídos ao utilizador."
        : "Participação rejeitada.";
    
    sendSuccess(
        [
            'participacao' => [
                'id' => $participacao_id,
                'estado' => $novo_estado,
                'pontos_atribuidos' => $pontos_a_atribuir,
                'id_utilizador' => (int)$participacao['id_utilizador'],
                'pontos_totais_user' => $novos_pontos_totais,
                'data_validacao' => date('Y-m-d H:i:s')
            ]
        ],
        $message,
        200
    );
    
} catch (Exception $e) {
    // Reverter transação em caso de erro
    $conn->rollback();
    
    logError("Erro ao validar participação", [
        'participacao_id' => $participacao_id,
        'erro' => $e->getMessage()
    ]);
    
    sendError("Erro ao validar participação: " . $e->getMessage(), 500);
}

?>