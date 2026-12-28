<?php
/**
 * ========================================
 * CONECTA-TE API - Validar Participação (Instituição)
 * ========================================
 * Endpoint: instituicoes_validar_participacao.php
 * Método: POST
 * Descrição: Instituição aprova ou rejeita participação nos seus conteúdos
 */

require_once 'api_config.php';
require_once 'notification_helper.php';

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use POST.", 405);
}

$authInst = requireInstituicaoAuth($conn);
$instituicao_id = (int)$authInst['id'];

// Verificar se instituição está ativa
$stmtInst = $conn->prepare("SELECT id, nome, ativo FROM instituicoes WHERE id = ?");
$stmtInst->bind_param("i", $instituicao_id);
$stmtInst->execute();
$inst = $stmtInst->get_result()->fetch_assoc();
$stmtInst->close();

if (!$inst || !$inst['ativo']) {
    sendError("Instituição não autorizada", 403);
}

// Dados
$data = getJsonInput();
validateRequired($data, ['participacao_id', 'acao']);

$participacao_id = (int)$data['participacao_id'];
$acao            = sanitize($data['acao']); // 'aprovar' | 'rejeitar'
$observacoes     = isset($data['observacoes']) ? sanitize($data['observacoes']) : null;

if ($participacao_id <= 0) {
    sendError("ID de participação inválido", 400);
}
if (!in_array($acao, ['aprovar', 'rejeitar'])) {
    sendError("Ação inválida. Use 'aprovar' ou 'rejeitar'", 400);
}

// ============================================
// VERIFICAR SE PARTICIPAÇÃO EXISTE E PERTENCE
// A UM CONTEÚDO DESTA INSTITUIÇÃO
// ============================================

$sqlCheck = "SELECT p.*, u.pontos AS pontos_atuais_user
             FROM participacoes p
             INNER JOIN utilizadores u ON p.id_utilizador = u.id
             WHERE p.id = ?";
$stmtCheck = $conn->prepare($sqlCheck);
$stmtCheck->bind_param("i", $participacao_id);
$stmtCheck->execute();
$participacao = $stmtCheck->get_result()->fetch_assoc();
$stmtCheck->close();

if (!$participacao) {
    sendError("Participação não encontrada", 404);
}

if ($participacao['estado'] !== 'pendente') {
    sendError("Esta participação já foi validada", 400, ['estado_atual' => $participacao['estado']]);
}

// Confirmar que o conteúdo pertence a esta instituição
$pertence = false;
if ($participacao['tipo'] === 'voluntariado') {
    $stmtOwn = $conn->prepare("SELECT id FROM voluntariados WHERE id = ? AND instituicao_id = ?");
    $stmtOwn->bind_param("ii", $participacao['id_atividade'], $instituicao_id);
    $stmtOwn->execute();
    $pertence = $stmtOwn->get_result()->num_rows > 0;
    $stmtOwn->close();
} elseif ($participacao['tipo'] === 'projeto') {
    $stmtOwn = $conn->prepare("SELECT id FROM projetos WHERE id = ? AND instituicao_id = ?");
    $stmtOwn->bind_param("ii", $participacao['id_atividade'], $instituicao_id);
    $stmtOwn->execute();
    $pertence = $stmtOwn->get_result()->num_rows > 0;
    $stmtOwn->close();
}

if (!$pertence) {
    sendError("Não tem permissão para validar esta participação", 403);
}

// ============================================
// TRANSAÇÃO
// ============================================

$conn->begin_transaction();

try {
    $novo_estado    = ($acao === 'aprovar') ? 'aprovada' : 'rejeitada';
    $pontos_atribuir = ($acao === 'aprovar') ? (int)$participacao['pontos_atribuir'] : 0;

    // Atualizar participação (sem id_instituicao_validador — pode não existir em produção)
    $sqlUpdate = "UPDATE participacoes
                  SET estado = ?,
                      data_validacao = NOW(),
                      observacoes_admin = ?
                  WHERE id = ?";
    $stmtUpd = $conn->prepare($sqlUpdate);
    $stmtUpd->bind_param("ssi", $novo_estado, $observacoes, $participacao_id);
    if (!$stmtUpd->execute()) {
        throw new Exception("Erro ao atualizar participação: " . $stmtUpd->error);
    }
    $stmtUpd->close();

    // Tentar registar instituição validadora (coluna pode não existir em produção)
    try {
        $stmtInst = $conn->prepare("UPDATE participacoes SET id_instituicao_validador = ? WHERE id = ?");
        if ($stmtInst) {
            $stmtInst->bind_param("ii", $instituicao_id, $participacao_id);
            $stmtInst->execute();
            $stmtInst->close();
        }
    } catch (Exception $e) {
        // Coluna ainda não migrada — ignorar silenciosamente
    }

    // Atribuir pontos se aprovada
    $novos_pontos = (int)$participacao['pontos_atuais_user'];
    if ($acao === 'aprovar' && $pontos_atribuir > 0) {
        $stmtPts = $conn->prepare("UPDATE utilizadores SET pontos = pontos + ? WHERE id = ?");
        $stmtPts->bind_param("ii", $pontos_atribuir, $participacao['id_utilizador']);
        if (!$stmtPts->execute()) {
            throw new Exception("Erro ao atribuir pontos: " . $stmtPts->error);
        }
        $stmtPts->close();
        $novos_pontos += $pontos_atribuir;
    }

    $conn->commit();

    // Log
    logActivity($acao === 'aprovar' ? "PARTICIPACAO_APROVADA_INST" : "PARTICIPACAO_REJEITADA_INST", [
        'id_participacao' => $participacao_id,
        'id_utilizador'   => $participacao['id_utilizador'],
        'id_instituicao'  => $instituicao_id,
        'pontos'          => $pontos_atribuir,
    ]);

    // Notificação push ao utilizador — best-effort (nunca falha o pedido)
    try {
        $nomeAtividade = $participacao['nome_atividade'] ?? 'atividade';
        if ($acao === 'aprovar') {
            notifyParticipacaoAprovada($conn, $participacao['id_utilizador'], $nomeAtividade, $pontos_atribuir);
        } else {
            notifyParticipacaoRejeitada($conn, $participacao['id_utilizador'], $nomeAtividade, $observacoes);
        }
    } catch (Exception $notifEx) {
        logError("Erro ao enviar notificação (não crítico)", ['erro' => $notifEx->getMessage()]);
    }

    $msg = ($acao === 'aprovar')
        ? "Participação aprovada! {$pontos_atribuir} pontos atribuídos."
        : "Participação rejeitada.";

    sendSuccess([
        'participacao' => [
            'id'               => $participacao_id,
            'estado'           => $novo_estado,
            'pontos_atribuidos'=> $pontos_atribuir,
            'pontos_totais'    => $novos_pontos,
        ]
    ], $msg, 200);

} catch (Exception $e) {
    $conn->rollback();
    logError("Erro ao validar participação (instituição)", ['erro' => $e->getMessage()]);
    sendError("Erro ao validar participação: " . $e->getMessage(), 500);
}
?>
