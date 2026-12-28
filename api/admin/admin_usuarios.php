<?php
/**
 * ========================================
 * CONECTA-TE API - Gestão de Utilizadores (Admin)
 * ========================================
 * Endpoint: admin_usuarios.php
 * Métodos: GET, PUT, DELETE
 * Descrição: CRUD de utilizadores para administradores
 */

require_once __DIR__ . '/admin_config.php';
require_once __DIR__ . '/../notification_helper.php';
require_once __DIR__ . '/../enviar_email.php';

$method = getRequestMethod();

// ============================================
// GET - LISTAR UTILIZADORES
// ============================================

if ($method === 'GET') {
    $admin = validarAdmin($conn);
    
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : 20;
    $offset = ($page - 1) * $limit;
    
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $orderBy = isset($_GET['order_by']) ? sanitize($_GET['order_by']) : 'data_criacao';
    $orderDirection = isset($_GET['order']) && strtoupper($_GET['order']) === 'ASC' ? 'ASC' : 'DESC';
    
    $allowedOrderFields = ['id', 'nome', 'email', 'tipo', 'pontos', 'data_criacao'];
    if (!in_array($orderBy, $allowedOrderFields)) {
        $orderBy = 'data_criacao';
    }
    
    // Verificar se a coluna email_verificado existe antes de a filtrar
    $colExists = $conn->query("SHOW COLUMNS FROM utilizadores LIKE 'email_verificado'");
    $filtrarVerificado = $colExists && $colExists->num_rows > 0;

    $whereConditions = $filtrarVerificado
        ? ["id > 0", "(email_verificado = 1 OR email_verificado IS NULL)"]
        : ["id > 0"];
    $params = [];
    $types = "";
    
    if ($search !== null) {
        $whereConditions[] = "(nome LIKE ? OR email LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "ss";
    }
    
    if ($tipo !== null && in_array($tipo, TIPOS_UTILIZADOR)) {
        $whereConditions[] = "tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }
    
    $whereClause = implode(" AND ", $whereConditions);
    
    $sqlCount = "SELECT COUNT(*) as total FROM utilizadores WHERE {$whereClause}";
    $stmtCount = $conn->prepare($sqlCount);
    
    if (!empty($params)) {
        $stmtCount->bind_param($types, ...$params);
    }
    
    $stmtCount->execute();
    $resultCount = $stmtCount->get_result();
    $totalUtilizadores = $resultCount->fetch_assoc()['total'];
    $stmtCount->close();
    
    $sqlUsers = "SELECT 
                    id, 
                    nome, 
                    email, 
                    tipo, 
                    pontos, 
                    telefone, 
                    morada, 
                    data_nascimento, 
                    data_criacao
                FROM utilizadores 
                WHERE {$whereClause}
                ORDER BY {$orderBy} {$orderDirection}
                LIMIT ? OFFSET ?";
    
    $stmtUsers = $conn->prepare($sqlUsers);
    
    $params[] = $limit;
    $params[] = $offset;
    $types .= "ii";
    
    if (!empty($params)) {
        $stmtUsers->bind_param($types, ...$params);
    }
    
    $stmtUsers->execute();
    $resultUsers = $stmtUsers->get_result();
    
    $utilizadores = [];
    while ($user = $resultUsers->fetch_assoc()) {
        // Contar participações
        $totalParticipacoes = 0;
        
        if (tabelaExiste($conn, 'participacoes')) {
            $sqlP = "SELECT COUNT(*) as total FROM participacoes WHERE id_utilizador = ?";
            $stmtP = $conn->prepare($sqlP);
            $stmtP->bind_param("i", $user['id']);
            $stmtP->execute();
            $resultP = $stmtP->get_result();
            $totalParticipacoes = $resultP->fetch_assoc()['total'];
            $stmtP->close();
        }
        
        $utilizadores[] = [
            'id' => (int)$user['id'],
            'nome' => $user['nome'],
            'email' => $user['email'],
            'tipo' => $user['tipo'],
            'pontos' => (int)$user['pontos'],
            'telefone' => $user['telefone'],
            'morada' => $user['morada'],
            'data_nascimento' => $user['data_nascimento'],
            'data_criacao' => $user['data_criacao'],
            'estatisticas' => [
                'total_participacoes' => (int)$totalParticipacoes
            ]
        ];
    }
    
    $stmtUsers->close();
    
    $totalPages = $totalUtilizadores > 0 ? ceil($totalUtilizadores / $limit) : 0;
    
    $pagination = [
        'current_page' => $page,
        'per_page' => $limit,
        'total_items' => (int)$totalUtilizadores,
        'total_pages' => $totalPages,
        'has_next_page' => $page < $totalPages,
        'has_previous_page' => $page > 1
    ];
    
    sendSuccess(
        [
            'utilizadores' => $utilizadores,
            'pagination' => $pagination
        ],
        "Utilizadores carregados com sucesso",
        200
    );
}

// ============================================
// PUT - EDITAR UTILIZADOR
// ============================================

elseif ($method === 'PUT') {
    $admin = validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_utilizador'];
    validateRequired($data, $requiredFields);
    
    $id_utilizador = (int)$data['id_utilizador'];
    
    $sqlCheckUser = "SELECT id, tipo FROM utilizadores WHERE id = ?";
    $stmtCheckUser = $conn->prepare($sqlCheckUser);
    $stmtCheckUser->bind_param("i", $id_utilizador);
    $stmtCheckUser->execute();
    $resultCheckUser = $stmtCheckUser->get_result();
    
    if ($resultCheckUser->num_rows === 0) {
        $stmtCheckUser->close();
        sendError("Utilizador não encontrado", 404);
    }
    
    $utilizador = $resultCheckUser->fetch_assoc();
    $stmtCheckUser->close();
    
    $updateFields = [];
    $params = [];
    $types = "";
    
    if (isset($data['nome']) && !empty(trim($data['nome']))) {
        $updateFields[] = "nome = ?";
        $params[] = sanitize($data['nome']);
        $types .= "s";
    }
    
    if (isset($data['email']) && !empty(trim($data['email']))) {
        validateEmail($data['email']);
        $updateFields[] = "email = ?";
        $params[] = sanitize($data['email']);
        $types .= "s";
    }
    
    if (isset($data['tipo']) && !empty(trim($data['tipo']))) {
        validateTipoUtilizador($data['tipo']);
        $updateFields[] = "tipo = ?";
        $params[] = sanitize($data['tipo']);
        $types .= "s";
    }
    
    if (isset($data['telefone'])) {
        $updateFields[] = "telefone = ?";
        $params[] = sanitize($data['telefone']);
        $types .= "s";
    }
    
    if (isset($data['morada'])) {
        $updateFields[] = "morada = ?";
        $params[] = sanitize($data['morada']);
        $types .= "s";
    }
    
    if (isset($data['data_nascimento'])) {
        $updateFields[] = "data_nascimento = ?";
        $params[] = sanitize($data['data_nascimento']);
        $types .= "s";
    }
    
    if (isset($data['pontos'])) {
        $updateFields[] = "pontos = ?";
        $params[] = (int)$data['pontos'];
        $types .= "i";
    }
    
    if (empty($updateFields)) {
        sendError("Nenhum campo para atualizar foi fornecido", 400);
    }
    
    $params[] = $id_utilizador;
    $types .= "i";
    
    $sqlUpdate = "UPDATE utilizadores SET " . implode(", ", $updateFields) . " WHERE id = ?";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    
    if (!$stmtUpdate) {
        logError("Erro ao preparar atualização de utilizador", ['error' => $conn->error]);
        sendError("Erro ao atualizar utilizador", 500);
    }
    
    $stmtUpdate->bind_param($types, ...$params);
    
    if (!$stmtUpdate->execute()) {
        $stmtUpdate->close();
        logError("Erro ao executar atualização de utilizador", ['error' => $conn->error]);
        sendError("Erro ao atualizar utilizador", 500);
    }
    
    $stmtUpdate->close();
    
    logActivity("Utilizador editado", ['id_utilizador' => $id_utilizador, 'campos_atualizados' => $updateFields]);
    
    sendSuccess(
        ['id_utilizador' => $id_utilizador],
        "Utilizador atualizado com sucesso",
        200
    );
}

// ============================================
// DELETE - REMOVER UTILIZADOR
// ============================================

elseif ($method === 'DELETE') {
    $admin = validarAdmin($conn);
    
    $data = getJsonInput();
    
    $requiredFields = ['id_utilizador'];
    validateRequired($data, $requiredFields);
    
    $id_utilizador = (int)$data['id_utilizador'];
    
    $motivo = isset($data['motivo']) ? sanitize($data['motivo']) : null;

    $sqlCheckUser = "SELECT id, nome, email, tipo, fcm_token FROM utilizadores WHERE id = ?";
    $stmtCheckUser = $conn->prepare($sqlCheckUser);
    $stmtCheckUser->bind_param("i", $id_utilizador);
    $stmtCheckUser->execute();
    $resultCheckUser = $stmtCheckUser->get_result();

    if ($resultCheckUser->num_rows === 0) {
        $stmtCheckUser->close();
        sendError("Utilizador não encontrado", 404);
    }

    $utilizador = $resultCheckUser->fetch_assoc();
    $stmtCheckUser->close();

    if ($utilizador['tipo'] === 'admin') {
        sendError("Não é possível remover utilizadores administradores", 403);
    }

    $motivoMsg = $motivo ? $motivo : 'Violação dos termos de utilização';
    $motivoDisplay = htmlspecialchars($motivoMsg);

    // Notificação push (separada para não bloquear o email se falhar)
    ob_start();
    try {
        @sendNotificationToUser(
            $conn,
            $id_utilizador,
            'Conta Eliminada',
            "A sua conta foi eliminada pelo administrador. Motivo: $motivoMsg",
            ['type' => 'conta_eliminada'],
            'geral'
        );
    } catch (Exception $e) {
        error_log("[ADMIN DELETE] Falha na notificação push: " . $e->getMessage());
    } catch (Error $e) {
        error_log("[ADMIN DELETE] Falha na notificação push: " . $e->getMessage());
    }
    ob_end_clean();

    // Email ao utilizador (independente da notificação push)
    try {
        $conteudoEmail = '
            <h2>A sua conta foi eliminada</h2>
            <p>Olá <strong>' . htmlspecialchars($utilizador['nome']) . '</strong>,</p>
            <p>Informamos que a sua conta na plataforma <strong>Conecta-te</strong> foi eliminada permanentemente por um administrador.</p>

            <div class="info-box">
                <strong>Motivo:</strong> ' . $motivoDisplay . '
            </div>

            <p>Se consideras que esta decisão foi tomada por engano, podes contactar-nos respondendo a este email.</p>
            <p style="color: #888; font-size: 13px;">Esta ação é permanente e não pode ser revertida.</p>';

        $corpoEmail = emailTemplate('Conta Eliminada', $conteudoEmail);
        $emailEnviado = enviarEmail($utilizador['email'], 'Conecta-te — A sua conta foi eliminada', $corpoEmail, $utilizador['nome']);
        if (!$emailEnviado) {
            error_log("[ADMIN DELETE] Falha ao enviar email para: " . $utilizador['email']);
        } else {
            error_log("[ADMIN DELETE] Email enviado com sucesso para: " . $utilizador['email']);
        }
    } catch (Exception $e) {
        error_log("[ADMIN DELETE] Exception no envio de email: " . $e->getMessage());
    } catch (Error $e) {
        error_log("[ADMIN DELETE] Error no envio de email: " . $e->getMessage());
    }

    $conn->begin_transaction();
    
    try {
        // Eliminar participações (usa user_id)
        if (tabelaExiste($conn, 'participacoes')) {
            $sqlDeleteParticipacoes = "DELETE FROM participacoes WHERE id_utilizador = ?";
            $stmtDeleteParticipacoes = $conn->prepare($sqlDeleteParticipacoes);
            $stmtDeleteParticipacoes->bind_param("i", $id_utilizador);
            $stmtDeleteParticipacoes->execute();
            $stmtDeleteParticipacoes->close();
        }
        
        // Eliminar recompensas (usa id_utilizador)
        if (tabelaExiste($conn, 'utilizadores_recompensas')) {
            $sqlDeleteRecompensas = "DELETE FROM utilizadores_recompensas WHERE id_utilizador = ?";
            $stmtDeleteRecompensas = $conn->prepare($sqlDeleteRecompensas);
            $stmtDeleteRecompensas->bind_param("i", $id_utilizador);
            $stmtDeleteRecompensas->execute();
            $stmtDeleteRecompensas->close();
        }
        
        // Nota: A tabela utilizadores_voluntariados não existe na BD
        
        $sqlDeleteUser = "DELETE FROM utilizadores WHERE id = ?";
        $stmtDeleteUser = $conn->prepare($sqlDeleteUser);
        $stmtDeleteUser->bind_param("i", $id_utilizador);
        $stmtDeleteUser->execute();
        $stmtDeleteUser->close();
        
        $conn->commit();
        
        logActivity("Utilizador removido", ['id_utilizador' => $id_utilizador]);
        
        sendSuccess(
            ['id_utilizador' => $id_utilizador],
            "Utilizador removido com sucesso",
            200
        );
        
    } catch (Exception $e) {
        $conn->rollback();
        logError("Erro ao remover utilizador", ['error' => $e->getMessage()]);
        sendError("Erro ao remover utilizador: " . $e->getMessage(), 500);
    }
}

else {
    sendError("Método não permitido", 405);
}

?>