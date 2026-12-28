<?php
/**
 * ========================================
 * CONECTA-TE - Marcar Voluntariados Expirados (Cron)
 * ========================================
 * Descrição: Tarefa agendada que marca voluntariados com
 *            data_inicio passada como inactivos.
 * Execução: Via cron job ou manualmente.
 */

// LIMPAR OUTPUT
ob_start();
ob_clean();

// Garantir que não há warnings visíveis
error_reporting(0);
ini_set('display_errors', 0);

/**
 * ========================================
 * CONECTA-TE - Script Automático
 * ========================================
 * Marca voluntariados expirados como "concluído"
 */

require_once 'api_config.php';

$resultados = [];

// 1. Marcar voluntariados expirados como concluídos
$sql = "UPDATE voluntariados
        SET estado = 'concluido'
        WHERE data_fim < CURDATE()
        AND data_fim IS NOT NULL
        AND estado = 'ativo'";
$conn->query($sql);
$resultados['voluntariados'] = $conn->affected_rows;

// 2. Marcar projetos expirados como concluídos
$sql = "UPDATE projetos
        SET estado = 'concluido'
        WHERE data_fim < CURDATE()
        AND data_fim IS NOT NULL
        AND estado = 'ativo'";
$conn->query($sql);
$resultados['projetos'] = $conn->affected_rows;

$total = $resultados['voluntariados'] + $resultados['projetos'];

logActivity("CONTEUDOS_AUTO_CONCLUIDOS", [
    'voluntariados' => $resultados['voluntariados'],
    'projetos' => $resultados['projetos'],
    'total' => $total,
    'data' => date('Y-m-d H:i:s')
]);

sendSuccess(
    $resultados,
    "{$total} conteúdos marcados como concluídos"
);

$conn->close();