<?php
/**
 * ========================================
 * CONECTA-TE API - Tipos de Projetos
 * ========================================
 * Endpoint: get_tipos_projetos.php
 * Método: GET
 * Descrição: Retorna tipos únicos de projetos ativos
 */

require_once 'api_config.php';

requireGet();

try {
    // Buscar tipos únicos de projetos ativos e aprovados
    $sql = "SELECT DISTINCT tipo
            FROM projetos
            WHERE estado = 'ativo'
            AND (status IS NULL OR status = '' OR status = 'aprovado')
            AND tipo IS NOT NULL
            AND tipo != ''
            ORDER BY tipo";
    
    $result = $conn->query($sql);
    
    if (!$result) {
        logError("Erro ao buscar tipos de projetos", ['error' => $conn->error]);
        sendError("Erro ao buscar tipos de projetos", 500);
    }
    
    $tipos = [];
    while ($row = $result->fetch_assoc()) {
        $tipos[] = $row['tipo'];
    }
    
    sendSuccess(
        ['tipos' => $tipos],
        "Tipos carregados com sucesso",
        200
    );
    
} catch (Exception $e) {
    logError("Exceção ao buscar tipos", ['error' => $e->getMessage()]);
    sendError("Erro ao buscar tipos de projetos", 500);
}
?>