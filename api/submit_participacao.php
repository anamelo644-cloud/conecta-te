<?php
/**
 * ========================================
 * CONECTA-TE API - Submeter Participação
 * ========================================
 * Sistema de pontos: 5 pontos para todas as participações
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

ini_set('display_errors', 0);
error_reporting(E_ALL);

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        'success' => false,
        'message' => 'Método não permitido. Use POST.'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

try {
    // ========================================
    // AUTENTICAÇÃO POR TOKEN
    // ========================================
    $authUser = requireAuth($conn);

    // ========================================
    // 1. VALIDAR CAMPOS OBRIGATÓRIOS
    // ========================================
    $required_fields = [
        'id_utilizador', 
        'tipo', 
        'id_atividade', 
        'nome_atividade', 
        'data_participacao', 
        'descricao_atividade'
    ];
    
    foreach ($required_fields as $field) {
        if (!isset($_POST[$field]) || (!is_numeric($_POST[$field]) && empty(trim($_POST[$field])))) {
            http_response_code(400);
            echo json_encode([
                'success' => false,
                'message' => "Campo obrigatório ausente: $field"
            ], JSON_UNESCAPED_UNICODE);
            exit;
        }
    }

    // ========================================
    // 2. VALIDAR UPLOAD DE FOTO
    // ========================================
    if (!isset($_FILES['foto']) || $_FILES['foto']['error'] !== UPLOAD_ERR_OK) {
        $error_msg = 'Foto comprovativa é obrigatória';
        
        if (isset($_FILES['foto'])) {
            $errors = [
                UPLOAD_ERR_INI_SIZE => 'Ficheiro muito grande (max: ' . ini_get('upload_max_filesize') . ')',
                UPLOAD_ERR_FORM_SIZE => 'Ficheiro excede tamanho máximo',
                UPLOAD_ERR_PARTIAL => 'Upload incompleto',
                UPLOAD_ERR_NO_FILE => 'Nenhum ficheiro enviado',
            ];
            $error_msg = $errors[$_FILES['foto']['error']] ?? $error_msg;
        }
        
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => $error_msg
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // ========================================
    // 3. OBTER E SANITIZAR DADOS
    // ========================================
    $id_utilizador = (int)$authUser['id'];
    $tipo = sanitize($_POST['tipo']);
    $id_atividade = (int)$_POST['id_atividade'];
    $nome_atividade = sanitize($_POST['nome_atividade']);
    $data_participacao = sanitize($_POST['data_participacao']);
    $descricao_atividade = sanitize($_POST['descricao_atividade']);

    // Validar tipo
    if (!in_array($tipo, ['voluntariado', 'projeto'])) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Tipo inválido. Use "voluntariado" ou "projeto"'
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // ========================================
    // 4. PROCESSAR UPLOAD DA FOTO
    // ========================================
    $foto = $_FILES['foto'];
    $extensoes_permitidas = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    $extensao = strtolower(pathinfo($foto['name'], PATHINFO_EXTENSION));

    if (!in_array($extensao, $extensoes_permitidas)) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Formato de imagem não suportado. Use JPG, PNG, GIF ou WebP.'
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // Gerar nome único para o ficheiro
    $nome_ficheiro = 'participacao_' . $id_utilizador . '_' . time() . '_' . uniqid() . '.' . $extensao;
    $diretorio_upload = __DIR__ . '/uploads/participacoes/';

    // Criar diretório se não existir
    if (!is_dir($diretorio_upload)) {
        if (!mkdir($diretorio_upload, 0755, true)) {
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'Erro ao criar diretório de upload'
            ], JSON_UNESCAPED_UNICODE);
            exit;
        }
    }

    $caminho_completo = $diretorio_upload . $nome_ficheiro;

    // Mover ficheiro
    if (!move_uploaded_file($foto['tmp_name'], $caminho_completo)) {
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Erro ao fazer upload da foto'
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // ========================================
    // 5. SISTEMA DE PONTOS
    // ========================================
    $pontos_atribuir = 5; // 5 pontos para todas as participações

    // ========================================
    // 6. INSERIR NA BASE DE DADOS
    // ========================================
    
    $sql = "INSERT INTO participacoes (
        id_utilizador, 
        tipo, 
        id_atividade, 
        nome_atividade, 
        data_participacao, 
        descricao_atividade, 
        foto_comprovativo, 
        estado, 
        pontos_atribuir,
        data_submissao
    ) VALUES (?, ?, ?, ?, ?, ?, ?, 'pendente', ?, NOW())";

    $stmt = $conn->prepare($sql);
    
    if (!$stmt) {
        // Apagar foto se erro na preparação
        if (file_exists($caminho_completo)) {
            unlink($caminho_completo);
        }
        
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Erro ao preparar query: ' . $conn->error
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
    
   
    $stmt->bind_param(
        "isissssi",         
        $id_utilizador,      
        $tipo,                 
        $id_atividade,       
        $nome_atividade,    
        $data_participacao,     
        $descricao_atividade, 
        $nome_ficheiro,        
        $pontos_atribuir      
    );

    if ($stmt->execute()) {
        $participacao_id = $stmt->insert_id;
        $stmt->close();

        // ========================================
        // 7. CONSTRUIR URL DA FOTO
        // ========================================
        $foto_url = "$baseApiUrl/uploads/participacoes/$nome_ficheiro";

        // ========================================
        // 8. LOG DE SUCESSO
        // ========================================
        logActivity("PARTICIPACAO_SUBMETIDA", [
            'id' => $participacao_id,
            'id_utilizador' => $id_utilizador,
            'tipo' => $tipo,
            'id_atividade' => $id_atividade,
            'pontos' => $pontos_atribuir
        ]);

        // Notificar admin por email
        try {
            require_once __DIR__ . '/admin_email_notify.php';
            notifyAdminNovaParticipacao($conn, $authUser['nome'], $nome_atividade, $tipo);
        } catch (\Throwable $e) {
            error_log("Erro ao notificar admin: " . $e->getMessage());
        }

        // Notificar instituição via FCM se o conteúdo pertencer a uma instituição
        try {
            require_once __DIR__ . '/notification_helper.php';
            $tabela = ($tipo === 'voluntariado') ? 'voluntariados' : 'projetos';
            $stmtInst = $conn->prepare("SELECT instituicao_id FROM $tabela WHERE id = ?");
            if ($stmtInst) {
                $stmtInst->bind_param("i", $id_atividade);
                $stmtInst->execute();
                $rowInst = $stmtInst->get_result()->fetch_assoc();
                $stmtInst->close();
                if (!empty($rowInst['instituicao_id'])) {
                    sendNotificationToInstituicao(
                        $conn,
                        (int)$rowInst['instituicao_id'],
                        'Nova Participação',
                        "{$authUser['nome']} submeteu uma participação em \"$nome_atividade\". Aceda ao separador Participações para validar.",
                        ['type' => 'nova_participacao', 'id_participacao' => (string)$participacao_id]
                    );
                }
            }
        } catch (\Throwable $e) {
            error_log("Erro ao notificar instituição: " . $e->getMessage());
        }

        // ========================================
        // 9. RETORNAR SUCESSO
        // ========================================
        http_response_code(201);
        echo json_encode([
            'success' => true,
            'message' => 'Participação submetida com sucesso! Aguarde aprovação do administrador.',
            'data' => [
                'id' => $participacao_id,
                'estado' => 'pendente',
                'pontos_atribuir' => $pontos_atribuir,
                'foto_url' => $foto_url
            ]
        ], JSON_UNESCAPED_UNICODE);
        
    } else {
        $stmt->close();
        
        // Apagar foto se erro ao guardar
        if (file_exists($caminho_completo)) {
            unlink($caminho_completo);
        }

        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Erro ao guardar participação: ' . $conn->error
        ], JSON_UNESCAPED_UNICODE);
    }

} catch (Exception $e) {
    error_log("ERRO em submit_participacao.php: " . $e->getMessage());
    
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Erro interno: ' . $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}

$conn->close();
?>