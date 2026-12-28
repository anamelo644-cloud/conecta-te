<?php
/**
 * ========================================
 * CONECTA-TE API - Categorias de Eventos
 * ========================================
 * Endpoint: get_categorias_eventos.php
 * Método: GET
 * Descrição: Retorna categorias de eventos disponíveis
 */

require_once 'api_config.php';

requireGet();

try {
    $categorias = [];

    // 1. Categorias da tabela categorias (se a tabela existir)
    try {
        $sql1 = "SELECT DISTINCT c.nome
                 FROM categorias c
                 INNER JOIN eventos e ON e.id_categoria = c.id
                 WHERE c.nome IS NOT NULL
                 AND c.nome != ''
                 AND (e.status IS NULL OR e.status = '' OR e.status = 'aprovado')
                 AND (e.data IS NULL OR e.data >= CURDATE())";

        $result1 = $conn->query($sql1);
        if ($result1) {
            while ($row = $result1->fetch_assoc()) {
                $categorias[] = $row['nome'];
            }
        }
    } catch (\Throwable $e) {
        // Tabela categorias pode não existir - ignorar
    }

    // 2. Tipos (tipo) de eventos visíveis na app
    $sql2 = "SELECT DISTINCT e.tipo
             FROM eventos e
             WHERE e.tipo IS NOT NULL
             AND e.tipo != ''
             AND (e.status IS NULL OR e.status = '' OR e.status = 'aprovado')
             AND (e.data IS NULL OR e.data >= CURDATE())";

    $result2 = $conn->query($sql2);
    if ($result2) {
        while ($row = $result2->fetch_assoc()) {
            $tipo = $row['tipo'];
            // Evitar duplicados (case-insensitive)
            $found = false;
            foreach ($categorias as $cat) {
                if (strtolower($cat) === strtolower($tipo)) {
                    $found = true;
                    break;
                }
            }
            if (!$found) {
                $categorias[] = ucfirst($tipo);
            }
        }
    }

    sort($categorias);

    sendSuccess(
        ['categorias' => $categorias],
        "Categorias de eventos carregadas com sucesso",
        200
    );

} catch (Exception $e) {
    logError("Exceção ao buscar categorias de eventos", ['error' => $e->getMessage()]);
    sendError("Erro ao buscar categorias de eventos", 500);
}
?>
