<?php
/**
 * ========================================
 * CONECTA-TE API - Tipos de Eventos
 * ========================================
 * Endpoint: get_tipos_eventos.php
 * Método: GET
 * Descrição: Retorna tipos únicos de eventos
 */

require_once 'api_config.php';

requireGet();

try {
    // Buscar tipos únicos de eventos
    $sql = "SELECT DISTINCT tipo 
            FROM eventos 
            WHERE tipo IS NOT NULL 
            AND tipo != ''
            ORDER BY tipo";
    
    $result = $conn->query($sql);
    
    if (!$result) {
        logError("Erro ao buscar tipos de eventos", ['error' => $conn->error]);
        sendError("Erro ao buscar tipos de eventos", 500);
    }
    
    $tipos = [];
    while ($row = $result->fetch_assoc()) {
        $tipos[] = $row['tipo'];
    }
    
    sendSuccess(
        ['tipos' => $tipos],
        "Tipos de eventos carregados com sucesso",
        200
    );
    
} catch (Exception $e) {
    logError("Exceção ao buscar tipos de eventos", ['error' => $e->getMessage()]);
    sendError("Erro ao buscar tipos de eventos", 500);
}
?>