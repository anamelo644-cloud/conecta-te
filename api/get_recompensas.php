<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Recompensas
 * ========================================
 * Endpoint: get_recompensas.php
 * Método: GET
 * Parâmetros opcionais: id_utilizador, apenas_disponiveis, order_by, order
 */

require_once 'api_config.php';

requireGet();

$id_utilizador = isset($_GET['id_utilizador']) ? (int)$_GET['id_utilizador'] : null;
$apenas_disponiveis = isset($_GET['apenas_disponiveis']) && $_GET['apenas_disponiveis'] === 'true';

$orderBy = isset($_GET['order_by']) ? sanitize($_GET['order_by']) : 'pontos_necessarios';
$orderDirection = isset($_GET['order']) && strtoupper($_GET['order']) === 'DESC' ? 'DESC' : 'ASC';

$allowedOrderFields = ['id', 'nome', 'descricao', 'pontos_necessarios', 'categoria'];
if (!in_array($orderBy, $allowedOrderFields)) {
    $orderBy = 'pontos_necessarios';
}

// Buscar pontos do utilizador (se fornecido)
$pontosUtilizador = null;
$tipoUtilizador = null;

if ($id_utilizador !== null && $id_utilizador > 0) {
    $sqlUser = "SELECT pontos, tipo FROM utilizadores WHERE id = ?";
    $stmtUser = $conn->prepare($sqlUser);

    if ($stmtUser) {
        $stmtUser->bind_param("i", $id_utilizador);
        $stmtUser->execute();
        $resultUser = $stmtUser->get_result();

        if ($resultUser->num_rows > 0) {
            $user = $resultUser->fetch_assoc();
            $pontosUtilizador = (int)$user['pontos'];
            $tipoUtilizador = $user['tipo'];
        }

        $stmtUser->close();
    }
}

// Buscar recompensas
$sql = "SELECT
            r.id,
            r.nome,
            r.descricao,
            r.pontos_necessarios,
            r.categoria,
            r.disponivel,
            r.imagem_url
        FROM recompensas r
        ORDER BY r.{$orderBy} {$orderDirection}";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    logError("Erro ao preparar query de recompensas", ['error' => $conn->error]);
    sendError("Erro ao buscar recompensas", 500);
}

$stmt->execute();
$result = $stmt->get_result();

$recompensas = [];

while ($row = $result->fetch_assoc()) {
    $recompensa = [
        'id' => (int)$row['id'],
        'nome' => $row['nome'],
        'descricao' => $row['descricao'],
        'pontos_necessarios' => (int)$row['pontos_necessarios'],
        'categoria' => $row['categoria'] ?? 'Produtos',
        'disponivel' => (bool)$row['disponivel'],
        'imagem_url' => $row['imagem_url']
    ];

    // Se foi fornecido ID de utilizador, adicionar informações personalizadas
    if ($pontosUtilizador !== null) {
        $podeResgatar = true;
        $motivoIndisponivel = null;

        // Verificar disponibilidade
        if (!$recompensa['disponivel']) {
            $podeResgatar = false;
            $motivoIndisponivel = 'Recompensa indisponível de momento';
        }
        // Verificar se é beneficiário
        elseif ($tipoUtilizador === 'beneficiario') {
            $podeResgatar = false;
            $motivoIndisponivel = 'Apenas ajudantes e híbridos podem resgatar recompensas';
        }
        // Verificar se tem pontos suficientes
        elseif ($pontosUtilizador < $recompensa['pontos_necessarios']) {
            $podeResgatar = false;
            $pontosFaltam = $recompensa['pontos_necessarios'] - $pontosUtilizador;
            $motivoIndisponivel = "Faltam {$pontosFaltam} pontos";
        }

        // Verificar se já resgatou esta recompensa (permanente - 1 vez por recompensa)
        if ($podeResgatar) {
            $sqlCheck = "SELECT id FROM resgates
                         WHERE id_utilizador = ? AND id_recompensa = ?";

            $stmtCheck = $conn->prepare($sqlCheck);
            $stmtCheck->bind_param("ii", $id_utilizador, $row['id']);
            $stmtCheck->execute();
            $resultCheck = $stmtCheck->get_result();

            if ($resultCheck->num_rows > 0) {
                $podeResgatar = false;
                $motivoIndisponivel = "Já resgatou esta recompensa";
            }

            $stmtCheck->close();
        }

        $recompensa['pode_resgatar'] = $podeResgatar;
        $recompensa['motivo_indisponivel'] = $motivoIndisponivel;

        // Calcular percentagem de progresso
        if ($recompensa['pontos_necessarios'] > 0) {
            $percentagem = min(100, round(($pontosUtilizador / $recompensa['pontos_necessarios']) * 100));
            $recompensa['progresso_percentagem'] = $percentagem;
        } else {
            $recompensa['progresso_percentagem'] = 100;
        }

        // Se apenas_disponiveis, filtrar
        if ($apenas_disponiveis && !$podeResgatar) {
            continue;
        }
    }

    $recompensas[] = $recompensa;
}

$stmt->close();

$estatisticas = [
    'total_recompensas' => count($recompensas)
];

if ($pontosUtilizador !== null) {
    $podeResgatar = array_filter($recompensas, function($r) {
        return isset($r['pode_resgatar']) && $r['pode_resgatar'];
    });

    $estatisticas['disponiveis_para_utilizador'] = count($podeResgatar);
    $estatisticas['pontos_utilizador'] = $pontosUtilizador;
}

if (empty($recompensas)) {
    sendSuccess([
        'recompensas' => [],
        'estatisticas' => $estatisticas
    ], "Nenhuma recompensa disponível no momento", 200);
}

sendSuccess([
    'recompensas' => $recompensas,
    'estatisticas' => $estatisticas
], "Recompensas carregadas com sucesso", 200);
?>
