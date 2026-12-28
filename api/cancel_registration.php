<?php
/**
 * CONECTA-TE API - Cancelar Registo
 * Elimina permanentemente uma conta não verificada.
 * Só funciona se email_verificado = 0.
 */

require_once 'api_config.php';

requirePost();

$authUser = requireAuth($conn);
$userId = (int)$authUser['id'];

// Confirmar que a conta ainda não está verificada
$stmt = $conn->prepare("SELECT email_verificado FROM utilizadores WHERE id = ?");
$stmt->bind_param("i", $userId);
$stmt->execute();
$result = $stmt->get_result();
$row = $result->fetch_assoc();
$stmt->close();

if (!$row) {
    sendError("Utilizador não encontrado", 404);
}

if (!empty($row['email_verificado'])) {
    sendError("Não é possível cancelar uma conta já verificada", 403);
}

$conn->begin_transaction();

try {
    // Eliminar registos dependentes
    $tables = [
        "DELETE FROM participacoes WHERE id_utilizador = ?",
        "DELETE FROM utilizadores_recompensas WHERE id_utilizador = ?",
        "DELETE FROM email_verificacao WHERE id_utilizador = ?",
    ];

    foreach ($tables as $sql) {
        $s = $conn->prepare($sql);
        if ($s) {
            $s->bind_param("i", $userId);
            $s->execute();
            $s->close();
        }
    }

    // Eliminar conta
    $stmtDel = $conn->prepare("DELETE FROM utilizadores WHERE id = ? AND (email_verificado = 0 OR email_verificado IS NULL)");
    $stmtDel->bind_param("i", $userId);
    $stmtDel->execute();
    $stmtDel->close();

    $conn->commit();

    sendSuccess(null, "Registo cancelado", 200);

} catch (Exception $e) {
    $conn->rollback();
    sendError("Erro ao cancelar registo: " . $e->getMessage(), 500);
}
?>
