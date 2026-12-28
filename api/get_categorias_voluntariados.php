<?php
/**
 * ========================================
 * CONECTA-TE API - Categorias de Voluntariados
 * ========================================
 * Endpoint: get_categorias_voluntariados.php
 * Método: GET
 * Descrição: Retorna categorias únicas de voluntariados ativos
 */

require_once 'api_config.php';

requireGet();

try {
    // Buscar categorias únicas de voluntariados visíveis na app
    $sql = "SELECT DISTINCT categoria
            FROM voluntariados
            WHERE estado = 'ativo'
            AND (status IS NULL OR status = '' OR status = 'aprovado')
            AND categoria IS NOT NULL
            AND categoria != ''
            ORDER BY categoria";
    
    $result = $conn->query($sql);
    
    if (!$result) {
        logError("Erro ao buscar categorias", ['error' => $conn->error]);
        sendError("Erro ao buscar categorias", 500);
    }
    
    $categorias = [];
    while ($row = $result->fetch_assoc()) {
        $categorias[] = $row['categoria'];
    }
    
    sendSuccess(
        ['categorias' => $categorias],
        "Categorias carregadas com sucesso",
        200
    );
    
} catch (Exception $e) {
    logError("Exceção ao buscar categorias", ['error' => $e->getMessage()]);
    sendError("Erro ao buscar categorias", 500);
}
?>