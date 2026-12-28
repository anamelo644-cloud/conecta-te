<?php
/**
 * ========================================
 * CONECTA-TE API - Apagar Participação
 * ========================================
 * Endpoint: delete_participacao.php
 * Método: POST
 * Descrição: Utilizador pode apagar participações pendentes
 */

require_once 'api_config.php';

requirePost();

// Autenticação por token
$authUser = requireAuth($conn);

// ============================================
// OBTER E VALIDAR DADOS
// ============================================

$data = getJsonInput();

validateRequired($data, ['participacao_id']);

$participacao_id = (int)$data['participacao_id'];
$id_utilizador = (int)$authUser['id'];
$is_admin = isset($data['is_admin']) ? (bool)$data['is_admin'] : false;

// Validações
if ($participacao_id <= 0) {
    sendError("ID de participação inválido", 400);
}

if (!$is_admin && $id_utilizador <= 0) {
    sendError("ID de utilizador inválido", 400);
}

// ============================================
// VERIFICAR SE PARTICIPAÇÃO EXISTE
// ============================================

// ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
$sqlCheck = "SELECT * FROM participacoes WHERE id = ?";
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

// ============================================
// VERIFICAR PERMISSÕES
// ============================================

if (!$is_admin) {
    // Utilizador normal só pode apagar as suas próprias participações pendentes
    if ($participacao['id_utilizador'] != $id_utilizador) {
        sendError("Sem permissão para apagar esta participação", 403);
    }
    
    if ($participacao['estado'] !== 'pendente') {
        sendError("Apenas participações pendentes podem ser apagadas", 400);
    }
}

// ============================================
// INICIAR TRANSAÇÃO
// ============================================

$conn->begin_transaction();

try {
    // Se a participação foi aprovada, remover pontos do utilizador
    if ($participacao['estado'] === 'aprovada' && $participacao['pontos_atribuir'] > 0) {
        $sqlUpdatePontos = "UPDATE utilizadores 
                            SET pontos = GREATEST(0, pontos - ?)
                            WHERE id = ?";
        
        $stmtUpdatePontos = $conn->prepare($sqlUpdatePontos);
        
        if (!$stmtUpdatePontos) {
            throw new Exception("Erro ao preparar remoção de pontos: " . $conn->error);
        }
        
        $stmtUpdatePontos->bind_param("ii", $participacao['pontos_atribuir'], $participacao['id_utilizador']);
        
        if (!$stmtUpdatePontos->execute()) {
            throw new Exception("Erro ao remover pontos: " . $stmtUpdatePontos->error);
        }
        
        $stmtUpdatePontos->close();
    }
    
    // ✅ CORRIGIDO: Usar tabela 'participacoes' em vez de 'participacoes_pendentes'
    $sqlDelete = "DELETE FROM participacoes WHERE id = ?";
    $stmtDelete = $conn->prepare($sqlDelete);
    
    if (!$stmtDelete) {
        throw new Exception("Erro ao preparar delete: " . $conn->error);
    }
    
    $stmtDelete->bind_param("i", $participacao_id);
    
    if (!$stmtDelete->execute()) {
        throw new Exception("Erro ao apagar participação: " . $stmtDelete->error);
    }
    
    $stmtDelete->close();
    
    // Confirmar transação
    $conn->commit();
    
    // Apagar fotografia do servidor
    $foto_path = __DIR__ . '/' . $participacao['foto_comprovativo'];
    if (file_exists($foto_path)) {
        @unlink($foto_path);
    }
    
    // Log da atividade
    logActivity("Participação apagada", [
        'id_participacao' => $participacao_id,
        'id_utilizador' => $participacao['id_utilizador'],
        'is_admin' => $is_admin,
        'estado_anterior' => $participacao['estado']
    ]);
    
    // ============================================
    // RESPOSTA DE SUCESSO
    // ============================================
    
    sendSuccess(
        [
            'participacao_id' => $participacao_id,
            'pontos_removidos' => ($participacao['estado'] === 'aprovada') ? (int)$participacao['pontos_atribuir'] : 0
        ],
        "Participação apagada com sucesso",
        200
    );
    
} catch (Exception $e) {
    // Reverter transação em caso de erro
    $conn->rollback();
    
    logError("Erro ao apagar participação", [
        'participacao_id' => $participacao_id,
        'erro' => $e->getMessage()
    ]);
    
    sendError("Erro ao apagar participação: " . $e->getMessage(), 500);
}

?>