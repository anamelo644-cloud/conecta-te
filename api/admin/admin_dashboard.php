<?php
/**
 * ========================================
 * CONECTA-TE API - Dashboard Admin
 * ========================================
 */

error_reporting(E_ALL);
ini_set('display_errors', 0); // IMPORTANTE: Desligar para produção
ini_set('display_startup_errors', 0);

require_once __DIR__ . '/admin_config.php';

$method = getRequestMethod();

if ($method !== 'GET') {
    sendError("Método não permitido", 405);
}

// Validar admin
$admin = validarAdmin($conn);

// ============================================
// 1. ESTATÍSTICAS DE UTILIZADORES
// ============================================

// Total de utilizadores (excluindo admins)
$colCheck = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
$verifFilter = ($colCheck && $colCheck->num_rows > 0)
    ? " AND (email_verificado = 1 OR email_verificado IS NULL)"
    : "";

$sqlTotalUsers = "SELECT COUNT(*) as total FROM utilizadores WHERE tipo != 'admin'{$verifFilter}";
$resultTotalUsers = $conn->query($sqlTotalUsers);
$totalUtilizadores = 0;

if ($resultTotalUsers === false) {
    logError("Erro na query total users", ['error' => $conn->error]);
} else if ($resultTotalUsers) {
    $row = $resultTotalUsers->fetch_assoc();
    $totalUtilizadores = (int)$row['total'];
}

// Novos utilizadores nos últimos 30 dias
$sqlNewUsers = "SELECT COUNT(*) as total FROM utilizadores
                WHERE data_criacao >= DATE_SUB(NOW(), INTERVAL 30 DAY)
                AND tipo != 'admin'{$verifFilter}";

$resultNewUsers = $conn->query($sqlNewUsers);
$novosUtilizadores = 0;

if ($resultNewUsers === false) {
    logError("Erro na query novos users", ['error' => $conn->error]);
} else if ($resultNewUsers) {
    $row = $resultNewUsers->fetch_assoc();
    $novosUtilizadores = (int)$row['total'];
}

// Utilizadores mais ativos (top 5 com mais pontos, apenas verificados e com pontos > 0)
$utilizadoresMaisAtivos = [];

$sqlTopUsers = "SELECT id, nome, email, tipo, pontos
                FROM utilizadores
                WHERE tipo != 'admin'
                AND pontos > 0
                {$verifFilter}
                ORDER BY pontos DESC
                LIMIT 5";

$resultTopUsers = $conn->query($sqlTopUsers);

if ($resultTopUsers === false) {
    logError("Erro na query top users", ['error' => $conn->error]);
} else if ($resultTopUsers && $resultTopUsers->num_rows > 0) {
    
    while ($user = $resultTopUsers->fetch_assoc()) {
        
        $participacoesEventos = 0;
        $sqlEventos = "SELECT COUNT(*) as total
                      FROM participacoes
                      WHERE id_utilizador = ? AND estado = 'aprovada'";
        $stmtEventos = $conn->prepare($sqlEventos);

        if ($stmtEventos !== false) {
            $stmtEventos->bind_param("i", $user['id']);
            $stmtEventos->execute();
            $resultEventos = $stmtEventos->get_result();
            $participacoesEventos = (int)$resultEventos->fetch_assoc()['total'];
            $stmtEventos->close();
        }
        
        // Verificar se tabela voluntariados_inscricoes existe
        $checkTableVoluntariados = $conn->query("SHOW TABLES LIKE 'voluntariados_inscricoes'");
        $tabelaVoluntariadosExiste = $checkTableVoluntariados && $checkTableVoluntariados->num_rows > 0;
        
        $participacoesVoluntariados = 0;
        if ($tabelaVoluntariadosExiste) {
            $sqlVoluntariados = "SELECT COUNT(*) as total 
                                FROM voluntariados_inscricoes 
                                WHERE id_utilizador = ? AND estado = 'confirmado'";
            $stmtVoluntariados = $conn->prepare($sqlVoluntariados);
            
            if ($stmtVoluntariados !== false) {
                $stmtVoluntariados->bind_param("i", $user['id']);
                $stmtVoluntariados->execute();
                $resultVoluntariados = $stmtVoluntariados->get_result();
                $participacoesVoluntariados = (int)$resultVoluntariados->fetch_assoc()['total'];
                $stmtVoluntariados->close();
            }
        }
        
        $utilizadoresMaisAtivos[] = [
            'id' => (int)$user['id'],
            'nome' => $user['nome'],
            'email' => $user['email'],
            'tipo' => $user['tipo'],
            'pontos' => (int)$user['pontos'],
            'total_participacoes' => $participacoesEventos + $participacoesVoluntariados
        ];
    }
}

// ============================================
// 2. ESTATÍSTICAS DE EVENTOS
// ============================================

$eventosAtivos = 0;
$sqlActiveEvents = "SELECT COUNT(*) as total FROM eventos WHERE data >= CURDATE()";
$resultActiveEvents = $conn->query($sqlActiveEvents);

if ($resultActiveEvents === false) {
    logError("Erro na query eventos ativos", ['error' => $conn->error]);
} else if ($resultActiveEvents) {
    $row = $resultActiveEvents->fetch_assoc();
    $eventosAtivos = (int)$row['total'];
}

$totalParticipacoesEventos = 0;
$sqlTotalParticipations = "SELECT COUNT(*) as total FROM participacoes";
$resultTotalParticipations = $conn->query($sqlTotalParticipations);

if ($resultTotalParticipations === false) {
    logError("Erro na query total participações", ['error' => $conn->error]);
} else if ($resultTotalParticipations) {
    $row = $resultTotalParticipations->fetch_assoc();
    $totalParticipacoesEventos = (int)$row['total'];
}

// ============================================
// 3. ESTATÍSTICAS DE VOLUNTARIADOS
// ============================================

$voluntariadosAtivos = 0;
$sqlActiveVolunteering = "SELECT COUNT(*) as total FROM voluntariados 
                          WHERE estado = 'ativo'
                          AND (data_fim IS NULL OR data_fim >= CURDATE())";
$resultActiveVolunteering = $conn->query($sqlActiveVolunteering);

if ($resultActiveVolunteering === false) {
    logError("Erro na query voluntariados ativos", ['error' => $conn->error]);
} else if ($resultActiveVolunteering) {
    $row = $resultActiveVolunteering->fetch_assoc();
    $voluntariadosAtivos = (int)$row['total'];
}

// ============================================
// 3.1. ESTATÍSTICAS DE PROJETOS
// ============================================

$projetosAtivos = 0;
$sqlActiveProjects = "SELECT COUNT(*) as total FROM projetos WHERE estado = 'ativo'";
$resultActiveProjects = $conn->query($sqlActiveProjects);
if ($resultActiveProjects && $row = $resultActiveProjects->fetch_assoc()) {
    $projetosAtivos = (int)$row['total'];
}

// ============================================
// 3.2. ESTATÍSTICAS DE PARTICIPAÇÕES
// ============================================

$totalParticipacoes = 0;
$sqlTotalPart = "SELECT COUNT(*) as total FROM participacoes";
$resultTotalPart = $conn->query($sqlTotalPart);
if ($resultTotalPart && $row = $resultTotalPart->fetch_assoc()) {
    $totalParticipacoes = (int)$row['total'];
}

$participacoesPendentes = 0;
$sqlPendPart = "SELECT COUNT(*) as total FROM participacoes WHERE estado = 'pendente'";
$resultPendPart = $conn->query($sqlPendPart);
if ($resultPendPart && $row = $resultPendPart->fetch_assoc()) {
    $participacoesPendentes = (int)$row['total'];
}

// ============================================
// 4. MONTAR RESPOSTA
// ============================================

$dashboard = [
    'utilizadores' => [
        'total' => $totalUtilizadores,
        'novos_30_dias' => $novosUtilizadores,
        'mais_ativos' => $utilizadoresMaisAtivos
    ],
    'eventos' => [
        'ativos' => $eventosAtivos
    ],
    'voluntariados' => [
        'ativos' => $voluntariadosAtivos
    ],
    'projetos' => [
        'ativos' => $projetosAtivos
    ],
    'participacoes_total' => $totalParticipacoes,
    'participacoes_pendentes' => $participacoesPendentes
];

// Log da atividade
logActivity("Dashboard consultado", ['id_admin' => $admin['id']]);

// Enviar resposta (SEM nenhum output antes!)
sendSuccess($dashboard, "Dashboard carregado com sucesso");
?>