<?php
/**
 * ========================================
 * CONECTA-TE API - Resgatar Recompensa
 * ========================================
 * Endpoint: resgatar_recompensa.php
 * Método: POST
 * Descrição: Permite utilizador trocar pontos por recompensas
 *            - Produtos: requer morada de envio, email com prazo 15 dias
 *            - Vouchers/Experiências: gera código único, email com código
 *            - Limite: 1 resgate por utilizador por recompensa (SEMPRE)
 */

require_once __DIR__ . '/api_config.php';
require_once __DIR__ . '/enviar_email.php';

// Email do administrador para notificações
define('ADMIN_EMAIL', 'conectate.suporte.pt@gmail.com');

// Criar tabela resgates se não existir
$conn->query("CREATE TABLE IF NOT EXISTS resgates (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_utilizador INT NOT NULL,
    id_recompensa INT NOT NULL,
    pontos_gastos INT NOT NULL,
    estado VARCHAR(50) DEFAULT 'pendente',
    morada_envio TEXT DEFAULT NULL,
    codigo VARCHAR(50) DEFAULT NULL,
    data_resgate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_utilizador) REFERENCES utilizadores(id),
    FOREIGN KEY (id_recompensa) REFERENCES recompensas(id)
)");

// Adicionar coluna total_resgates se não existir
$conn->query("ALTER TABLE recompensas ADD COLUMN IF NOT EXISTS total_resgates INT DEFAULT 0");

requirePost();

// Autenticação por token
$authUser = requireAuth($conn);

// ============================================
// 1. OBTER E VALIDAR DADOS DO PEDIDO
// ============================================

$data = getJsonInput();

validateRequired($data, ['id_recompensa']);

$id_utilizador = (int)$authUser['id'];
$id_recompensa = (int)$data['id_recompensa'];
$morada_envio = isset($data['morada_envio']) ? trim($data['morada_envio']) : null;

// ============================================
// 2. VALIDAÇÕES DE DADOS
// ============================================

if ($id_utilizador <= 0) {
    sendError("ID de utilizador inválido", 400);
}

if ($id_recompensa <= 0) {
    sendError("ID de recompensa inválido", 400);
}

// ============================================
// 3. BUSCAR DADOS DO UTILIZADOR E RECOMPENSA
// ============================================

$sqlDados = "SELECT
                u.id as user_id,
                u.nome as user_nome,
                u.email as user_email,
                u.tipo as user_tipo,
                u.pontos as user_pontos,
                u.morada as user_morada,
                r.id as recompensa_id,
                r.nome as recompensa_nome,
                r.descricao as recompensa_descricao,
                r.pontos_necessarios as recompensa_pontos,
                r.categoria as recompensa_categoria,
                r.disponivel as recompensa_disponivel
            FROM utilizadores u
            CROSS JOIN recompensas r
            WHERE u.id = ? AND r.id = ?";

$stmtDados = $conn->prepare($sqlDados);

if (!$stmtDados) {
    logError("Erro ao preparar query de dados", ['error' => $conn->error]);
    sendError("Erro ao processar resgate", 500);
}

$stmtDados->bind_param("ii", $id_utilizador, $id_recompensa);
$stmtDados->execute();
$resultDados = $stmtDados->get_result();

if ($resultDados->num_rows === 0) {
    $stmtDados->close();
    sendError("Utilizador ou recompensa não encontrados", 404);
}

$dados = $resultDados->fetch_assoc();
$stmtDados->close();

// ============================================
// 4. VALIDAÇÕES DE REGRAS DE NEGÓCIO
// ============================================

// Verificar se recompensa está disponível
if ($dados['recompensa_disponivel'] == 0) {
    sendError("Esta recompensa não está disponível de momento", 400);
}

// Verificar tipo de utilizador
if ($dados['user_tipo'] === 'beneficiario') {
    sendError("Apenas ajudantes e híbridos podem resgatar recompensas. Beneficiários têm acesso a apoios específicos.", 403);
}

$pontosNecessarios = (int)$dados['recompensa_pontos'];
$pontosAtuais = (int)$dados['user_pontos'];

// Verificar pontos suficientes
if ($pontosAtuais < $pontosNecessarios) {
    sendError(
        "Pontos insuficientes para resgatar esta recompensa",
        400,
        [
            'pontos_necessarios' => $pontosNecessarios,
            'pontos_atuais' => $pontosAtuais,
            'pontos_faltam' => $pontosNecessarios - $pontosAtuais
        ]
    );
}

// Determinar se é produto físico ou digital
$categoria = $dados['recompensa_categoria'] ?? 'Produtos';
$isProdutoFisico = ($categoria === 'Produtos');

// Verificar morada para produtos físicos
if ($isProdutoFisico && empty($morada_envio)) {
    // Usar morada do perfil se não foi fornecida
    if (!empty($dados['user_morada'])) {
        $morada_envio = $dados['user_morada'];
    } else {
        sendError("Morada de envio é obrigatória para produtos físicos", 400);
    }
}

// ============================================
// 5. VERIFICAR SE JÁ RESGATOU ESTA RECOMPENSA
// ============================================

$sqlCheck = "SELECT id FROM resgates
             WHERE id_utilizador = ? AND id_recompensa = ?";

$stmtCheck = $conn->prepare($sqlCheck);

if (!$stmtCheck) {
    logError("Erro ao preparar verificação de resgate", ['error' => $conn->error]);
    sendError("Erro ao processar resgate", 500);
}

$stmtCheck->bind_param("ii", $id_utilizador, $id_recompensa);
$stmtCheck->execute();
$resultCheck = $stmtCheck->get_result();

if ($resultCheck->num_rows > 0) {
    $stmtCheck->close();
    sendError("Já resgatou esta recompensa anteriormente. Cada recompensa só pode ser resgatada uma vez.", 400);
}

$stmtCheck->close();

// ============================================
// 6. GERAR CÓDIGO PARA VOUCHERS/EXPERIÊNCIAS
// ============================================

$codigo = null;
if (!$isProdutoFisico) {
    // Gerar código único: PREFIXO-RANDOM
    $prefixo = ($categoria === 'Vouchers') ? 'VOU' : 'EXP';
    $codigo = $prefixo . '-' . strtoupper(substr(md5(uniqid(mt_rand(), true)), 0, 8));
}

// ============================================
// 7. EXECUTAR TRANSAÇÃO
// ============================================

$conn->begin_transaction();

try {
    $novosPontos = $pontosAtuais - $pontosNecessarios;

    // 7.1 Deduzir pontos do utilizador
    $sqlUpdatePontos = "UPDATE utilizadores SET pontos = ? WHERE id = ?";
    $stmtUpdatePontos = $conn->prepare($sqlUpdatePontos);

    if (!$stmtUpdatePontos) {
        throw new Exception("Erro ao preparar atualização de pontos: " . $conn->error);
    }

    $stmtUpdatePontos->bind_param("ii", $novosPontos, $id_utilizador);

    if (!$stmtUpdatePontos->execute()) {
        throw new Exception("Erro ao deduzir pontos: " . $stmtUpdatePontos->error);
    }

    if ($stmtUpdatePontos->affected_rows !== 1) {
        throw new Exception("Falha ao atualizar pontos do utilizador");
    }

    $stmtUpdatePontos->close();

    // 7.2 Inserir registo na tabela resgates
    $sqlInsert = "INSERT INTO resgates (id_utilizador, id_recompensa, pontos_gastos, estado, morada_envio, codigo, data_resgate)
                  VALUES (?, ?, ?, 'pendente', ?, ?, NOW())";

    $stmtInsert = $conn->prepare($sqlInsert);

    if (!$stmtInsert) {
        throw new Exception("Erro ao preparar inserção de resgate: " . $conn->error);
    }

    $stmtInsert->bind_param("iiiss", $id_utilizador, $id_recompensa, $pontosNecessarios, $morada_envio, $codigo);

    if (!$stmtInsert->execute()) {
        throw new Exception("Erro ao registar resgate: " . $stmtInsert->error);
    }

    $resgate_id = $stmtInsert->insert_id;
    $stmtInsert->close();

    // 7.3 Atualizar contador de resgates na recompensa
    $sqlUpdateRecompensa = "UPDATE recompensas SET total_resgates = total_resgates + 1 WHERE id = ?";
    $stmtUpdateRecompensa = $conn->prepare($sqlUpdateRecompensa);
    if ($stmtUpdateRecompensa) {
        $stmtUpdateRecompensa->bind_param("i", $id_recompensa);
        $stmtUpdateRecompensa->execute();
        $stmtUpdateRecompensa->close();
    }

    $conn->commit();

} catch (Exception $e) {
    $conn->rollback();

    logError("Erro ao resgatar recompensa", [
        'id_utilizador' => $id_utilizador,
        'id_recompensa' => $id_recompensa,
        'error' => $e->getMessage()
    ]);

    sendError("Erro ao processar resgate. Tente novamente.", 500);
}

// ============================================
// 8. ENVIAR EMAILS
// ============================================

$nomeRecompensa = $dados['recompensa_nome'] ?? $dados['recompensa_descricao'];
$emailEnviado = false;
$emailAdminEnviado = false;

try {
    // Email para o utilizador
    if ($isProdutoFisico) {
        // Produto físico - email com morada e prazo 15 dias úteis
        $corpoEmail = emailResgateProduto(
            $dados['user_nome'],
            $nomeRecompensa,
            $pontosNecessarios,
            $morada_envio
        );
        $emailEnviado = enviarEmail(
            $dados['user_email'],
            'Conecta-te - Resgate Confirmado',
            $corpoEmail,
            $dados['user_nome']
        );
    } else {
        // Voucher/Experiência - email com código
        $corpoEmail = emailResgateDigital(
            $dados['user_nome'],
            $nomeRecompensa,
            $pontosNecessarios,
            $codigo
        );
        $emailEnviado = enviarEmail(
            $dados['user_email'],
            'Conecta-te - O seu código de resgate',
            $corpoEmail,
            $dados['user_nome']
        );
    }

    // Email para o admin (notificação de novo resgate)
    $corpoEmailAdmin = emailNotificacaoAdmin(
        $dados['user_nome'],
        $dados['user_email'],
        $nomeRecompensa,
        $pontosNecessarios,
        $morada_envio,
        $codigo
    );
    $emailAdminEnviado = enviarEmail(
        ADMIN_EMAIL,
        'Conecta-te - Novo Resgate de Recompensa',
        $corpoEmailAdmin
    );

} catch (Exception $e) {
    logError("Erro ao enviar emails de resgate", [
        'id_resgate' => $resgate_id,
        'error' => $e->getMessage()
    ]);
}

// ============================================
// 9. REGISTAR ATIVIDADE
// ============================================

logActivity("RECOMPENSA_RESGATADA", [
    'id_resgate' => $resgate_id,
    'id_utilizador' => $id_utilizador,
    'id_recompensa' => $id_recompensa,
    'categoria' => $categoria,
    'pontos_gastos' => $pontosNecessarios,
    'pontos_restantes' => $novosPontos,
    'morada_envio' => $morada_envio,
    'codigo' => $codigo,
    'email_utilizador_enviado' => $emailEnviado,
    'email_admin_enviado' => $emailAdminEnviado
]);

// ============================================
// 10. MONTAR RESPOSTA
// ============================================

$responseData = [
    'resgate' => [
        'id' => (int)$resgate_id,
        'estado' => 'pendente',
        'codigo' => $codigo,
        'morada_envio' => $morada_envio,
        'data_resgate' => date('Y-m-d H:i:s'),
        'data_resgate_formatada' => date('d/m/Y H:i')
    ],
    'recompensa' => [
        'id' => (int)$dados['recompensa_id'],
        'nome' => $nomeRecompensa,
        'descricao' => $dados['recompensa_descricao'],
        'categoria' => $categoria,
        'pontos_necessarios' => $pontosNecessarios
    ],
    'pontos' => [
        'anteriores' => $pontosAtuais,
        'gastos' => $pontosNecessarios,
        'atuais' => $novosPontos
    ],
    'email' => [
        'enviado_utilizador' => $emailEnviado,
        'enviado_admin' => $emailAdminEnviado
    ]
];

// ============================================
// 11. MENSAGEM PERSONALIZADA
// ============================================

if ($isProdutoFisico) {
    $mensagem = "Resgate confirmado! A sua recompensa será enviada para a morada indicada num prazo de 15 dias úteis.";
} else {
    $mensagem = "Resgate confirmado! O código foi enviado para o seu email.";
}

if (!$emailEnviado) {
    $mensagem .= " (Nota: Houve um problema ao enviar o email de confirmação)";
}

sendSuccess($responseData, $mensagem, 201);

// ============================================
// FIM DO ENDPOINT
// ============================================
?>
