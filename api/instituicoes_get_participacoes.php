<?php
/**
 * ========================================
 * CONECTA-TE API - Listar Participações da Instituição
 * ========================================
 * Endpoint: instituicoes_get_participacoes.php
 * Método: GET
 * Descrição: Instituição vê participações submetidas nos seus conteúdos
 */

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

if (getRequestMethod() !== 'GET') {
    sendError("Método não permitido. Use GET.", 405);
}

$authInst = requireInstituicaoAuth($conn);
$instituicao_id = (int)$authInst['id'];

// Verificar se instituição está ativa
$stmtInst = $conn->prepare("SELECT id, nome, ativo FROM instituicoes WHERE id = ?");
$stmtInst->bind_param("i", $instituicao_id);
$stmtInst->execute();
$inst = $stmtInst->get_result()->fetch_assoc();
$stmtInst->close();

if (!$inst || !$inst['ativo']) {
    sendError("Instituição não autorizada", 403);
}

// Parâmetros de filtro
$status_filter = isset($_GET['status']) ? sanitize($_GET['status']) : 'todas';
$valid_statuses = ['pendente', 'aprovada', 'rejeitada', 'todas'];
if (!in_array($status_filter, $valid_statuses)) {
    sendError("Status inválido", 400);
}

$page  = isset($_GET['page'])  ? max(1, (int)$_GET['page'])            : 1;
$limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 50;
$offset = ($page - 1) * $limit;

// ============================================
// QUERY PRINCIPAL
// Participações cujo id_atividade pertence a um
// voluntariado OU projeto desta instituição
// ============================================

$statusCond = $status_filter !== 'todas' ? "AND p.estado = '$status_filter'" : '';

$sql = "SELECT
            p.id,
            p.id_utilizador,
            p.tipo,
            p.id_atividade,
            p.nome_atividade,
            DATE_FORMAT(p.data_participacao, '%d/%m/%Y') AS data_participacao_formatada,
            p.descricao_atividade,
            p.foto_comprovativo,
            p.pontos_atribuir,
            p.estado,
            DATE_FORMAT(p.data_submissao, '%d/%m/%Y %H:%i') AS data_submissao_formatada,
            DATE_FORMAT(p.data_validacao, '%d/%m/%Y %H:%i') AS data_validacao_formatada,
            p.observacoes_admin,
            u.nome AS utilizador_nome,
            u.email AS utilizador_email,
            u.foto_perfil AS utilizador_foto
        FROM participacoes p
        INNER JOIN utilizadores u ON p.id_utilizador = u.id
        WHERE (
            (p.tipo = 'voluntariado' AND p.id_atividade IN (
                SELECT id FROM voluntariados WHERE instituicao_id = $instituicao_id
            ))
            OR
            (p.tipo = 'projeto' AND p.id_atividade IN (
                SELECT id FROM projetos WHERE instituicao_id = $instituicao_id
            ))
        )
        $statusCond
        ORDER BY p.data_submissao DESC
        LIMIT ? OFFSET ?";

$stmt = $conn->prepare($sql);
$stmt->bind_param("ii", $limit, $offset);
$stmt->execute();
$result = $stmt->get_result();

$participacoes = [];
while ($row = $result->fetch_assoc()) {
    // URL da foto comprovativa
    $fotoUrl = null;
    if (!empty($row['foto_comprovativo'])) {
        $foto = ltrim($row['foto_comprovativo'], '/');
        if (strpos($foto, 'uploads/') === false) {
            $foto = 'uploads/participacoes/' . $foto;
        }
        $fotoUrl = $baseApiUrl . '/' . $foto;
    }

    // URL da foto de perfil do utilizador
    $utilizadorFotoUrl = null;
    if (!empty($row['utilizador_foto'])) {
        if (preg_match('/^https?:\/\//', $row['utilizador_foto'])) {
            $utilizadorFotoUrl = $row['utilizador_foto'];
        } else {
            $utilizadorFotoUrl = $baseApiUrl . '/' . ltrim($row['utilizador_foto'], '/');
        }
    }

    $participacoes[] = [
        'id'                         => (int)$row['id'],
        'id_utilizador'              => (int)$row['id_utilizador'],
        'tipo'                       => $row['tipo'],
        'id_atividade'               => (int)$row['id_atividade'],
        'nome_atividade'             => $row['nome_atividade'],
        'data_participacao_formatada'=> $row['data_participacao_formatada'],
        'descricao_atividade'        => $row['descricao_atividade'],
        'foto_url'                   => $fotoUrl,
        'pontos_atribuir'            => (int)$row['pontos_atribuir'],
        'estado'                     => $row['estado'],
        'data_submissao_formatada'   => $row['data_submissao_formatada'],
        'data_validacao_formatada'   => $row['data_validacao_formatada'],
        'observacoes'                => $row['observacoes_admin'],
        'utilizador_nome'            => $row['utilizador_nome'],
        'utilizador_email'           => $row['utilizador_email'],
        'utilizador_foto'            => $utilizadorFotoUrl,
    ];
}
$stmt->close();

// Estatísticas
$sqlStats = "SELECT
                SUM(1) AS total,
                SUM(CASE WHEN p.estado = 'pendente'  THEN 1 ELSE 0 END) AS pendentes,
                SUM(CASE WHEN p.estado = 'aprovada'  THEN 1 ELSE 0 END) AS aprovadas,
                SUM(CASE WHEN p.estado = 'rejeitada' THEN 1 ELSE 0 END) AS rejeitadas
             FROM participacoes p
             WHERE (
                 (p.tipo = 'voluntariado' AND p.id_atividade IN (
                     SELECT id FROM voluntariados WHERE instituicao_id = $instituicao_id
                 ))
                 OR
                 (p.tipo = 'projeto' AND p.id_atividade IN (
                     SELECT id FROM projetos WHERE instituicao_id = $instituicao_id
                 ))
             )";

$stats = $conn->query($sqlStats)->fetch_assoc();

sendSuccess([
    'participacoes'  => $participacoes,
    'total_resultados' => count($participacoes),
    'filtro_aplicado'  => $status_filter,
    'estatisticas' => [
        'total'      => (int)($stats['total'] ?? 0),
        'pendentes'  => (int)($stats['pendentes'] ?? 0),
        'aprovadas'  => (int)($stats['aprovadas'] ?? 0),
        'rejeitadas' => (int)($stats['rejeitadas'] ?? 0),
    ],
], "Participações carregadas", 200);
?>
