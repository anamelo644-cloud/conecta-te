<?php
/**
 * ========================================
 * CONECTA-TE API - Obter Histórico de Resgates
 * ========================================
 * Endpoint: get_resgates.php
 * Método: GET
 * Parâmetro: id_utilizador
 * Descrição: Retorna histórico de resgates do utilizador
 */

require_once __DIR__ . '/api_config.php';

requireGet();

// Autenticação por token
$authUser = requireAuth($conn);

// ============================================
// 1. VALIDAR PARÂMETROS
// ============================================

$idUtilizador = (int)$authUser['id'];

if ($idUtilizador <= 0) {
    sendError("Parâmetro obrigatório: id_utilizador", 400);
}

// ============================================
// 2. BUSCAR RESGATES DO UTILIZADOR
// ============================================

$sql = "SELECT
            r.id,
            r.id_utilizador,
            r.id_recompensa,
            r.pontos_gastos,
            r.estado,
            r.morada_envio,
            r.codigo,
            r.data_resgate,
            rec.nome,
            rec.descricao,
            rec.categoria
        FROM resgates r
        LEFT JOIN recompensas rec ON r.id_recompensa = rec.id
        WHERE r.id_utilizador = ?
        ORDER BY r.data_resgate DESC";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar query de resgates", ['error' => $conn->error]);
    sendError("Erro ao buscar resgates", 500);
}

$stmt->bind_param("i", $idUtilizador);
$stmt->execute();
$result = $stmt->get_result();

$resgates = [];
while ($row = $result->fetch_assoc()) {
    $resgates[] = [
        'id' => (int)$row['id'],
        'id_recompensa' => (int)$row['id_recompensa'],
        'nome' => $row['nome'] ?? $row['descricao'] ?? 'Recompensa',
        'descricao' => $row['descricao'],
        'categoria' => $row['categoria'] ?? 'Produtos',
        'pontos_gastos' => (int)$row['pontos_gastos'],
        'estado' => $row['estado'],
        'morada_envio' => $row['morada_envio'],
        'codigo' => $row['codigo'],
        'data_resgate' => $row['data_resgate'],
        'data_resgate_formatada' => $row['data_resgate'] ? date('d/m/Y H:i', strtotime($row['data_resgate'])) : null
    ];
}

$stmt->close();

// ============================================
// 3. CALCULAR ESTATÍSTICAS
// ============================================

$totalResgates = count($resgates);
$totalPontosGastos = 0;

foreach ($resgates as $resgate) {
    $totalPontosGastos += $resgate['pontos_gastos'];
}

// ============================================
// 4. RETORNAR RESPOSTA
// ============================================

sendSuccess([
    'resgates' => $resgates,
    'estatisticas' => [
        'total_resgates' => $totalResgates,
        'total_pontos_gastos' => $totalPontosGastos
    ]
], 'Resgates obtidos com sucesso');
?>
