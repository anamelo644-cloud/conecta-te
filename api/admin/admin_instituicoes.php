<?php
// admin/admin_instituicoes.php
// Gestão de instituições no painel admin

require_once __DIR__ . '/../api_config.php';
require_once __DIR__ . '/admin_config.php';
require_once __DIR__ . '/../notification_helper.php';

header('Content-Type: application/json; charset=utf-8');

$method = $_SERVER['REQUEST_METHOD'];

// Verificar admin (sessão)
$admin = validarAdmin($conn);

if ($method !== 'GET') {
    $data = json_decode(file_get_contents('php://input'), true);
}

switch ($method) {
    case 'GET':
        if (isset($_GET['action'])) {
            switch ($_GET['action']) {
                case 'conteudos':
                    getInstituicaoConteudos($_GET);
                    break;
                default:
                    getInstituicoes($_GET);
            }
        } else {
            getInstituicoes($_GET);
        }
        break;

    case 'PUT':
        updateInstituicao($data);
        break;

    case 'DELETE':
        deleteInstituicao($data);
        break;

    default:
        sendError('Método não suportado', 405);
}

/**
 * Listar todas as instituições
 */
function getInstituicoes($params) {
    global $conn;

    $page = intval($params['page'] ?? 1);
    $limit = intval($params['limit'] ?? 20);
    $offset = ($page - 1) * $limit;
    $status = $params['status'] ?? null;
    $search = $params['search'] ?? null;

    // Construir query
    $whereConditions = [];
    $queryParams = [];
    $types = '';

    if ($status) {
        if ($status === 'pendente') {
            $whereConditions[] = 'i.ativo = 0 AND i.motivo_rejeicao IS NULL';
        } elseif ($status === 'aprovado') {
            $whereConditions[] = 'i.ativo = 1';
        } elseif ($status === 'rejeitado') {
            $whereConditions[] = 'i.ativo = 0 AND i.motivo_rejeicao IS NOT NULL';
        }
    }

    if ($search) {
        $whereConditions[] = '(i.nome LIKE ? OR i.email LIKE ? OR i.nif LIKE ?)';
        $searchTerm = "%$search%";
        $queryParams[] = $searchTerm;
        $queryParams[] = $searchTerm;
        $queryParams[] = $searchTerm;
        $types .= 'sss';
    }

    $whereClause = count($whereConditions) > 0 ? 'WHERE ' . implode(' AND ', $whereConditions) : '';

    // Contar total
    $countQuery = "SELECT COUNT(*) as total FROM instituicoes i $whereClause";
    $stmt = $conn->prepare($countQuery);
    if (!empty($queryParams)) {
        $stmt->bind_param($types, ...$queryParams);
    }
    $stmt->execute();
    $total = $stmt->get_result()->fetch_assoc()['total'];

    // Buscar instituições
    $query = "
        SELECT
            i.*,
            (SELECT COUNT(*) FROM eventos WHERE instituicao_id = i.id) as total_eventos,
            (SELECT COUNT(*) FROM voluntariados WHERE instituicao_id = i.id) as total_voluntariados,
            (SELECT COUNT(*) FROM projetos WHERE instituicao_id = i.id) as total_projetos,
            (SELECT COUNT(*) FROM donativos WHERE instituicao_id = i.id) as total_donativos
        FROM instituicoes i
        $whereClause
        ORDER BY i.criado_em DESC
        LIMIT $limit OFFSET $offset
    ";

    $stmt = $conn->prepare($query);
    if (!empty($queryParams)) {
        $stmt->bind_param($types, ...$queryParams);
    }
    $stmt->execute();
    $result = $stmt->get_result();

    $instituicoes = [];
    while ($row = $result->fetch_assoc()) {
        // Decode areas_atuacao
        if ($row['areas_atuacao']) {
            $row['areas_atuacao'] = json_decode($row['areas_atuacao'], true);
        }

        // Determinar status
        if ($row['ativo']) {
            $row['status'] = 'aprovado';
        } elseif ($row['motivo_rejeicao']) {
            $row['status'] = 'rejeitado';
        } else {
            $row['status'] = 'pendente';
        }

        // Remover password
        unset($row['password']);

        $instituicoes[] = $row;
    }

    // Estatísticas gerais
    $statsQuery = "
        SELECT
            COUNT(*) as total,
            SUM(CASE WHEN ativo = 1 THEN 1 ELSE 0 END) as aprovadas,
            SUM(CASE WHEN ativo = 0 AND motivo_rejeicao IS NULL THEN 1 ELSE 0 END) as pendentes,
            SUM(CASE WHEN ativo = 0 AND motivo_rejeicao IS NOT NULL THEN 1 ELSE 0 END) as rejeitadas
        FROM instituicoes
    ";
    $statsResult = $conn->query($statsQuery);
    $stats = $statsResult->fetch_assoc();

    sendSuccess([
        'instituicoes' => $instituicoes,
        'estatisticas' => $stats,
        'pagination' => [
            'total' => intval($total),
            'page' => $page,
            'limit' => $limit,
            'total_pages' => ceil($total / $limit)
        ]
    ]);
}

/**
 * Obter conteúdos de uma instituição
 */
function getInstituicaoConteudos($params) {
    global $conn;

    $instituicaoId = intval($params['instituicao_id'] ?? 0);
    if (!$instituicaoId) {
        sendError('ID da instituição obrigatório', 400);
    }

    $tipoConteudo = $params['tipo'] ?? null;
    $status = $params['status_conteudo'] ?? null;

    $conteudos = [];

    // Helper para executar query de conteúdos
    $fetchConteudos = function($tableName, $tipoLabel, $dateCol = 'data_criacao') use ($conn, $instituicaoId, $status) {
        $query = "SELECT *, '$tipoLabel' as tipo_conteudo, $dateCol as data_criacao_norm FROM $tableName WHERE instituicao_id = ? AND (deleted_at IS NULL)";
        if ($status) $query .= " AND status = ?";
        $query .= " ORDER BY $dateCol DESC";

        $stmt = $conn->prepare($query);
        if (!$stmt) {
            error_log("Erro ao preparar query conteudos ($tableName): " . $conn->error);
            return [];
        }
        if ($status) {
            $stmt->bind_param('is', $instituicaoId, $status);
        } else {
            $stmt->bind_param('i', $instituicaoId);
        }
        $stmt->execute();
        $result = $stmt->get_result();
        $rows = [];
        while ($row = $result->fetch_assoc()) {
            // Normalizar campo de data para 'data_criacao'
            if ($dateCol !== 'data_criacao' && isset($row[$dateCol])) {
                $row['data_criacao'] = $row[$dateCol];
            }
            $rows[] = $row;
        }
        $stmt->close();
        return $rows;
    };

    // Eventos
    if (!$tipoConteudo || $tipoConteudo === 'evento') {
        $conteudos = array_merge($conteudos, $fetchConteudos('eventos', 'evento'));
    }

    // Voluntariados
    if (!$tipoConteudo || $tipoConteudo === 'voluntariado') {
        $conteudos = array_merge($conteudos, $fetchConteudos('voluntariados', 'voluntariado'));
    }

    // Projetos
    if (!$tipoConteudo || $tipoConteudo === 'projeto') {
        $conteudos = array_merge($conteudos, $fetchConteudos('projetos', 'projeto'));
    }

    // Donativos (usa 'criado_em' em vez de 'data_criacao')
    if (!$tipoConteudo || $tipoConteudo === 'donativo') {
        $conteudos = array_merge($conteudos, $fetchConteudos('donativos', 'donativo', 'criado_em'));
    }

    // Ordenar por data de criação (normalizada)
    usort($conteudos, function($a, $b) {
        $dateA = $a['data_criacao'] ?? $a['criado_em'] ?? '2000-01-01';
        $dateB = $b['data_criacao'] ?? $b['criado_em'] ?? '2000-01-01';
        return strtotime($dateB) - strtotime($dateA);
    });

    sendSuccess([
        'conteudos' => $conteudos
    ]);
}

/**
 * Aprovar ou Rejeitar instituição / Aprovar ou rejeitar conteúdo
 */
function updateInstituicao($data) {
    global $conn;

    $action = $data['action'] ?? null;

    // Aprovar/Rejeitar CONTEÚDO de instituição
    if ($action === 'aprovar_conteudo' || $action === 'rejeitar_conteudo') {
        $tipoConteudo = $data['tipo_conteudo'] ?? null;
        $conteudoId = intval($data['conteudo_id'] ?? 0);
        $mensagemAdmin = $data['mensagem_admin'] ?? null;

        if (!$tipoConteudo || !$conteudoId) {
            sendError('Tipo e ID do conteúdo obrigatórios', 400);
        }

        $table = '';
        switch ($tipoConteudo) {
            case 'evento': $table = 'eventos'; break;
            case 'voluntariado': $table = 'voluntariados'; break;
            case 'projeto': $table = 'projetos'; break;
            case 'donativo': $table = 'donativos'; break;
            default: sendError('Tipo de conteúdo inválido', 400);
        }

        $status = $action === 'aprovar_conteudo' ? 'aprovado' : 'rejeitado';

        // Obter dados do conteudo para notificacao (inclui status anterior)
        $stmtInfo = $conn->prepare("SELECT nome, instituicao_id, status FROM $table WHERE id = ?");
        $stmtInfo->bind_param('i', $conteudoId);
        $stmtInfo->execute();
        $infoResult = $stmtInfo->get_result()->fetch_assoc();
        $nomeConteudo = $infoResult['nome'] ?? 'Conteúdo';
        $instId = $infoResult['instituicao_id'] ?? null;
        $prevStatus = $infoResult['status'] ?? 'pendente'; // Status ANTES de atualizar
        $stmtInfo->close();

        $query = "UPDATE $table SET status = ?, mensagem_admin = ? WHERE id = ?";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('ssi', $status, $mensagemAdmin, $conteudoId);

        if ($stmt->execute()) {
            $verb = $action === 'aprovar_conteudo' ? 'aprovado' : 'rejeitado';

            // Enviar notificacoes push
            try {
                if ($action === 'aprovar_conteudo') {
                    // 1. Notificar instituição
                    if ($instId) {
                        @notifyConteudoAprovado($conn, $instId, $nomeConteudo, $tipoConteudo);
                    }
                    // 2. Notificar utilizadores (nova publicação ou atualização)
                    if ($prevStatus === 'aprovado') {
                        // Re-aprovação após edição → conteúdo atualizado
                        @notifyConteudoAtualizadoUsers($tipoConteudo, $nomeConteudo, $conteudoId);
                    } else {
                        // Primeira aprovação → novo conteúdo disponível
                        @notifyNovoConteudoUsers($conn, $nomeConteudo, $tipoConteudo, $conteudoId);
                    }
                } else {
                    // Rejeição → notificar apenas a instituição
                    if ($instId) {
                        @notifyConteudoRejeitado($conn, $instId, $nomeConteudo, $tipoConteudo, $mensagemAdmin);
                    }
                }
            } catch (Exception $e) {
                error_log("Erro ao enviar notificacao: " . $e->getMessage());
            }

            sendSuccess("Conteúdo $verb com sucesso");
        } else {
            sendError('Erro ao atualizar conteúdo', 500);
        }
        return;
    }

    // Aprovar/Rejeitar INSTITUIÇÃO
    $instituicaoId = intval($data['id_instituicao'] ?? 0);

    if (!$instituicaoId) {
        sendError('ID da instituição obrigatório', 400);
    }

    // Obter nome da instituicao para notificacoes
    $stmtNome = $conn->prepare("SELECT nome FROM instituicoes WHERE id = ?");
    $stmtNome->bind_param('i', $instituicaoId);
    $stmtNome->execute();
    $nomeResult = $stmtNome->get_result()->fetch_assoc();
    $nomeInstituicao = $nomeResult['nome'] ?? 'Instituição';
    $stmtNome->close();

    if ($action === 'aprovar') {
        $query = "UPDATE instituicoes SET ativo = 1, motivo_rejeicao = NULL WHERE id = ?";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('i', $instituicaoId);

        if ($stmt->execute()) {
            logActivity('ADMIN_APROVAR_INSTITUICAO', ['instituicao_id' => $instituicaoId]);

            // Enviar notificacao push
            try {
                @notifyInstituicaoAprovada($conn, $instituicaoId, $nomeInstituicao);
            } catch (Exception $e) {
                error_log("Erro ao enviar notificacao: " . $e->getMessage());
            }

            sendSuccess('Instituição aprovada com sucesso');
        } else {
            sendError('Erro ao aprovar instituição', 500);
        }

    } elseif ($action === 'rejeitar') {
        $motivo = $data['motivo_rejeicao'] ?? 'Sem motivo especificado';

        $query = "UPDATE instituicoes SET ativo = 0, motivo_rejeicao = ? WHERE id = ?";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('si', $motivo, $instituicaoId);

        if ($stmt->execute()) {
            logActivity('ADMIN_REJEITAR_INSTITUICAO', ['instituicao_id' => $instituicaoId, 'motivo' => $motivo]);

            // Enviar notificacao push
            try {
                @notifyInstituicaoRejeitada($conn, $instituicaoId, $nomeInstituicao, $motivo);
            } catch (Exception $e) {
                error_log("Erro ao enviar notificacao: " . $e->getMessage());
            }

            sendSuccess('Instituição rejeitada');
        } else {
            sendError('Erro ao rejeitar instituição', 500);
        }

    } elseif ($action === 'reativar') {
        $query = "UPDATE instituicoes SET ativo = 1, motivo_rejeicao = NULL WHERE id = ?";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('i', $instituicaoId);

        if ($stmt->execute()) {
            sendSuccess('Instituição reativada com sucesso');
        } else {
            sendError('Erro ao reativar instituição', 500);
        }

    } else {
        sendError('Ação inválida', 400);
    }
}

/**
 * Eliminar instituição (soft delete apenas se não tiver conteúdos)
 */
function deleteInstituicao($data) {
    global $conn;

    $instituicaoId = intval($data['id_instituicao'] ?? 0);

    if (!$instituicaoId) {
        sendError('ID da instituição obrigatório', 400);
    }

    // Verificar se tem conteúdos
    $checkQuery = "
        SELECT
            (SELECT COUNT(*) FROM eventos WHERE instituicao_id = ?) +
            (SELECT COUNT(*) FROM voluntariados WHERE instituicao_id = ?) +
            (SELECT COUNT(*) FROM projetos WHERE instituicao_id = ?) +
            (SELECT COUNT(*) FROM donativos WHERE instituicao_id = ?) as total_conteudos
    ";
    $stmt = $conn->prepare($checkQuery);
    $stmt->bind_param('iiii', $instituicaoId, $instituicaoId, $instituicaoId, $instituicaoId);
    $stmt->execute();
    $result = $stmt->get_result()->fetch_assoc();

    if ($result['total_conteudos'] > 0) {
        sendError('Não é possível eliminar instituição com conteúdos associados. Elimine primeiro os conteúdos.', 400);
    }

    // Eliminar instituição
    $query = "DELETE FROM instituicoes WHERE id = ?";
    $stmt = $conn->prepare($query);
    $stmt->bind_param('i', $instituicaoId);

    if ($stmt->execute()) {
        logActivity('ADMIN_ELIMINAR_INSTITUICAO', ['instituicao_id' => $instituicaoId]);
        sendSuccess('Instituição eliminada com sucesso');
    } else {
        sendError('Erro ao eliminar instituição', 500);
    }
}
?>
