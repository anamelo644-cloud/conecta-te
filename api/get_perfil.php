<?php
/**
 * ========================================
 * CONECTA-TE API - Obter Perfil Completo
 * ========================================
 * Endpoint: get_perfil.php
 * Método: GET
 * Descrição: Retorna dados completos do utilizador + estatísticas
 */

require_once 'api_config.php';

// Aceitar GET ou POST
if (getRequestMethod() !== 'GET' && getRequestMethod() !== 'POST') {
    sendError("Método não permitido. Use GET ou POST.", 405);
}

// ============================================
// AUTENTICAÇÃO POR TOKEN
// ============================================
$authUser = requireAuth($conn);

// ============================================
// 1. OBTER ID DO UTILIZADOR (do token autenticado)
// ============================================

$id_utilizador = (int)$authUser['id'];

// ============================================
// 2. BUSCAR DADOS DO UTILIZADOR
// ============================================

$sqlUser = "SELECT
                id,
                nome,
                email,
                tipo,
                pontos,
                telefone,
                morada,
                data_nascimento,
                data_criacao,
                foto_perfil,
                idade,
                genero
            FROM utilizadores
            WHERE id = ?";

$stmtUser = $conn->prepare($sqlUser);

if (!$stmtUser) {
    logError("Erro ao preparar query de perfil", ['error' => $conn->error]);
    sendError("Erro ao buscar perfil", 500);
}

$stmtUser->bind_param("i", $id_utilizador);
$stmtUser->execute();
$resultUser = $stmtUser->get_result();

if ($resultUser->num_rows === 0) {
    $stmtUser->close();
    sendError("Utilizador não encontrado", 404);
}

$utilizador = $resultUser->fetch_assoc();
$stmtUser->close();

// ============================================
// 3. BUSCAR ESTATÍSTICAS - EVENTOS
// ============================================

// Total de participações submetidas
$sqlEventos = "SELECT COUNT(*) as total FROM participacoes WHERE id_utilizador = ?";
$stmtEventos = $conn->prepare($sqlEventos);
$stmtEventos->bind_param("i", $id_utilizador);
$stmtEventos->execute();
$resultEventos = $stmtEventos->get_result();
$totalEventos = $resultEventos->fetch_assoc()['total'];
$stmtEventos->close();

// Próximos eventos inscritos (se tabela participacoes_eventos existir)
$proximosEventos = [];
$checkTable = $conn->query("SHOW TABLES LIKE 'participacoes_eventos'");
if ($checkTable && $checkTable->num_rows > 0) {
    $sqlProximosEventos = "SELECT
                                e.id,
                                e.nome,
                                e.data,
                                e.localizacao,
                                e.tipo
                            FROM participacoes_eventos pe
                            INNER JOIN eventos e ON pe.id_evento = e.id
                            WHERE pe.id_utilizador = ?
                            AND e.data >= CURDATE()
                            ORDER BY e.data ASC
                            LIMIT 5";

    $stmtProximos = $conn->prepare($sqlProximosEventos);
    if ($stmtProximos) {
        $stmtProximos->bind_param("i", $id_utilizador);
        $stmtProximos->execute();
        $resultProximos = $stmtProximos->get_result();

        while ($row = $resultProximos->fetch_assoc()) {
            $proximosEventos[] = [
                'id' => (int)$row['id'],
                'nome' => $row['nome'],
                'data' => $row['data'],
                'data_formatada' => date('d/m/Y', strtotime($row['data'])),
                'localizacao' => $row['localizacao'],
                'tipo' => $row['tipo']
            ];
        }
        $stmtProximos->close();
    }
}

// ============================================
// 4. BUSCAR ESTATÍSTICAS - RECOMPENSAS
// ============================================

$totalRecompensas = 0;
$ultimasRecompensas = [];
$checkResgates = $conn->query("SHOW TABLES LIKE 'resgates'");
if ($checkResgates && $checkResgates->num_rows > 0) {
    $sqlRecompensas = "SELECT COUNT(*) as total FROM resgates WHERE id_utilizador = ?";
    $stmtRecompensas = $conn->prepare($sqlRecompensas);
    $stmtRecompensas->bind_param("i", $id_utilizador);
    $stmtRecompensas->execute();
    $resultRecompensas = $stmtRecompensas->get_result();
    $totalRecompensas = $resultRecompensas->fetch_assoc()['total'];
    $stmtRecompensas->close();

    // Últimas recompensas resgatadas
    $sqlUltimasRecompensas = "SELECT
                                    r.id,
                                    r.nome as descricao,
                                    r.pontos_necessarios,
                                    res.data_resgate
                                FROM resgates res
                                INNER JOIN recompensas r ON res.id_recompensa = r.id
                                WHERE res.id_utilizador = ?
                                ORDER BY res.data_resgate DESC
                                LIMIT 5";

    $stmtUltimas = $conn->prepare($sqlUltimasRecompensas);
    if ($stmtUltimas) {
        $stmtUltimas->bind_param("i", $id_utilizador);
        $stmtUltimas->execute();
        $resultUltimas = $stmtUltimas->get_result();
        while ($row = $resultUltimas->fetch_assoc()) {
            $ultimasRecompensas[] = [
                'id' => (int)$row['id'],
                'descricao' => $row['descricao'],
                'pontos_necessarios' => (int)$row['pontos_necessarios'],
                'data_resgate' => $row['data_resgate'],
                'data_resgate_formatada' => date('d/m/Y H:i', strtotime($row['data_resgate']))
            ];
        }
        $stmtUltimas->close();
    }
}

// ============================================
// 5. BUSCAR ESTATÍSTICAS - CERTIFICADOS
// ============================================

$totalCertificados = 0;
$certificadosRecentes = [];
$checkCertificados = $conn->query("SHOW TABLES LIKE 'certificados'");
if ($checkCertificados && $checkCertificados->num_rows > 0) {
    $sqlCertificados = "SELECT COUNT(*) as total FROM certificados WHERE id_utilizador = ?";
    $stmtCertificados = $conn->prepare($sqlCertificados);
    $stmtCertificados->bind_param("i", $id_utilizador);
    $stmtCertificados->execute();
    $resultCertificados = $stmtCertificados->get_result();
    $totalCertificados = $resultCertificados->fetch_assoc()['total'];
    $stmtCertificados->close();

    // Certificados recentes
    $sqlCertificadosRecentes = "SELECT
                                    c.id,
                                    c.pdf_link,
                                    c.data_emissao,
                                    e.nome as evento_nome
                                FROM certificados c
                                INNER JOIN eventos e ON c.id_evento = e.id
                                WHERE c.id_utilizador = ?
                                ORDER BY c.data_emissao DESC
                                LIMIT 5";

    $stmtCertRecentes = $conn->prepare($sqlCertificadosRecentes);
    if ($stmtCertRecentes) {
        $stmtCertRecentes->bind_param("i", $id_utilizador);
        $stmtCertRecentes->execute();
        $resultCertRecentes = $stmtCertRecentes->get_result();
        while ($row = $resultCertRecentes->fetch_assoc()) {
            $certificadosRecentes[] = [
                'id' => (int)$row['id'],
                'evento_nome' => $row['evento_nome'],
                'pdf_link' => $row['pdf_link'],
                'data_emissao' => $row['data_emissao'],
                'data_emissao_formatada' => date('d/m/Y', strtotime($row['data_emissao']))
            ];
        }
        $stmtCertRecentes->close();
    }
}

// ============================================
// 6. CALCULAR RANKING DO UTILIZADOR
// ============================================

$sqlRanking = "SELECT COUNT(*) + 1 as posicao 
               FROM utilizadores 
               WHERE pontos > ?";

$stmtRanking = $conn->prepare($sqlRanking);
$stmtRanking->bind_param("i", $utilizador['pontos']);
$stmtRanking->execute();
$resultRanking = $stmtRanking->get_result();
$posicaoRanking = $resultRanking->fetch_assoc()['posicao'];
$stmtRanking->close();

// ============================================
// 7. CALCULAR IDADE (SE DATA DE NASCIMENTO EXISTIR)
// ============================================

$idade = null;
if (!empty($utilizador['data_nascimento'])) {
    $dataNasc = new DateTime($utilizador['data_nascimento']);
    $hoje = new DateTime();
    $idade = $hoje->diff($dataNasc)->y;
}

// ============================================
// 8. CALCULAR TEMPO NA PLATAFORMA
// ============================================

$dataCriacao = new DateTime($utilizador['data_criacao']);
$hoje = new DateTime();
$diasNaPlataforma = $hoje->diff($dataCriacao)->days;

// ============================================
// 9. MONTAR RESPOSTA COMPLETA
// ============================================

$perfilCompleto = [
    // Dados pessoais
    'dados_pessoais' => [
        'id' => (int)$utilizador['id'],
        'nome' => $utilizador['nome'],
        'email' => $utilizador['email'],
        'tipo' => $utilizador['tipo'],
        'telefone' => $utilizador['telefone'],
        'morada' => $utilizador['morada'],
        'data_nascimento' => $utilizador['data_nascimento'],
        'idade' => $idade,
        'genero' => $utilizador['genero'] ?? null,
        'foto_perfil' => $utilizador['foto_perfil'] ?? null,
        'data_criacao' => $utilizador['data_criacao'],
        'data_criacao_formatada' => date('d/m/Y', strtotime($utilizador['data_criacao'])),
        'dias_na_plataforma' => (int)$diasNaPlataforma
    ],
    
    // Sistema de pontos
    'pontos' => [
        'total' => (int)$utilizador['pontos'],
        'posicao_ranking' => (int)$posicaoRanking
    ],
    
    // Estatísticas gerais
    'estatisticas' => [
        'total_eventos' => (int)$totalEventos,
        'total_recompensas' => (int)$totalRecompensas,
        'total_certificados' => (int)$totalCertificados
    ],
    
    // Próximos eventos
    'proximos_eventos' => $proximosEventos,
    
    // Últimas recompensas
    'ultimas_recompensas' => $ultimasRecompensas,
    
    // Certificados recentes
    'certificados_recentes' => $certificadosRecentes,
    
    // Badges/Conquistas (baseado em estatísticas)
    'badges' => [
        'participante_ativo' => $totalEventos >= 5,
        'veterano' => $diasNaPlataforma >= 30,
        'colecionador' => $totalRecompensas >= 3,
        'top_10' => $posicaoRanking <= 10,
        'iniciante' => $totalEventos >= 1 && $totalEventos < 5
    ]
];

// ============================================
// 10. REGISTAR ACESSO AO PERFIL
// ============================================

logActivity("PERFIL_VISUALIZADO", [
    'id_utilizador' => $id_utilizador,
    'ip' => $_SERVER['REMOTE_ADDR'] ?? 'desconhecido'
]);

// ============================================
// 11. ENVIAR RESPOSTA
// ============================================

sendSuccess(
    $perfilCompleto,
    "Perfil carregado com sucesso",
    200
);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>