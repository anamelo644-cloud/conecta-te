<?php
/**
 * ========================================
 * CONECTA-TE - Notificações Email para Admin
 * ========================================
 * Envia email ao(s) administrador(es) quando
 * chegam novas entradas ao sistema.
 */

require_once __DIR__ . '/enviar_email.php';

/**
 * URL base do painel admin (usa o IP do servidor para funcionar no telemovel)
 */
function getPainelUrl() {
    $host = $_SERVER['HTTP_HOST'] ?? $_SERVER['SERVER_ADDR'] ?? 'localhost';
    $protocol = (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on') ? 'https' : 'http';
    return $protocol . '://' . $host . '/conecta_te_api/admin/painel_admin.php';
}

/**
 * Obter emails dos administradores
 */
function getAdminEmails($conn) {
    $emails = [];
    $sql = "SELECT email, nome FROM utilizadores WHERE tipo = 'admin'";
    $result = $conn->query($sql);
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $emails[] = ['email' => $row['email'], 'nome' => $row['nome']];
        }
    }
    return $emails;
}

/**
 * Enviar email a todos os admins
 */
function notifyAllAdmins($conn, $assunto, $corpoHtml) {
    $admins = getAdminEmails($conn);
    foreach ($admins as $admin) {
        try {
            enviarEmail($admin['email'], $assunto, $corpoHtml, $admin['nome']);
        } catch (\Throwable $e) {
            error_log("Erro ao enviar email admin ({$admin['email']}): " . $e->getMessage());
        }
    }
}

// ============================================
// TEMPLATES DE NOTIFICACAO
// ============================================

/**
 * Novo utilizador registado
 */
function notifyAdminNovoUtilizador($conn, $nome, $email, $tipo) {
    $conteudo = '
        <h2>Novo Utilizador Registado</h2>
        <p>Um novo utilizador criou conta na plataforma:</p>
        <div class="info-box">
            <strong>Nome:</strong> ' . htmlspecialchars($nome) . '<br>
            <strong>Email:</strong> ' . htmlspecialchars($email) . '<br>
            <strong>Tipo:</strong> ' . htmlspecialchars($tipo) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p>Pode ver os detalhes no <a href="' . getPainelUrl() . '" style="color: #2E7D32; font-weight: bold;">Painel de Administração</a>.</p>';

    $html = emailTemplate('Novo Utilizador', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Novo Utilizador: ' . $nome, $html);
}

/**
 * Nova instituição registada (pendente aprovação)
 */
function notifyAdminNovaInstituicao($conn, $nome, $email, $tipoInstituicao) {
    $conteudo = '
        <h2>Nova Instituição Registada</h2>
        <p>Uma nova instituição submeteu registo e <strong style="color: #FF9800;">aguarda aprovação</strong>:</p>
        <div class="info-box">
            <strong>Nome:</strong> ' . htmlspecialchars($nome) . '<br>
            <strong>Email:</strong> ' . htmlspecialchars($email) . '<br>
            <strong>Tipo:</strong> ' . htmlspecialchars($tipoInstituicao) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p style="color: #E65100;"><strong>Ação necessária:</strong> Aceda ao painel para aprovar ou rejeitar esta instituição.</p>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate('Nova Instituição Pendente', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Nova Instituição Pendente: ' . $nome, $html);
}

/**
 * Novo conteúdo criado por instituição (voluntariado/evento/projeto)
 */
function notifyAdminNovoConteudo($conn, $tipoConteudo, $titulo, $nomeInstituicao) {
    $tipoLabel = [
        'voluntariado' => 'Voluntariado',
        'evento' => 'Evento',
        'projeto' => 'Projeto Social'
    ];

    $label = $tipoLabel[$tipoConteudo] ?? ucfirst($tipoConteudo);

    $conteudo = '
        <h2>Novo ' . $label . ' Submetido</h2>
        <p>Uma instituição submeteu novo conteúdo que <strong style="color: #FF9800;">aguarda aprovação</strong>:</p>
        <div class="info-box">
            <strong>Tipo:</strong> ' . $label . '<br>
            <strong>Título:</strong> ' . htmlspecialchars($titulo) . '<br>
            <strong>Instituição:</strong> ' . htmlspecialchars($nomeInstituicao) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p style="color: #E65100;"><strong>Ação necessária:</strong> Aceda ao painel para aprovar ou rejeitar.</p>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate('Novo ' . $label . ' Pendente', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Novo ' . $label . ': ' . $titulo, $html);
}

/**
 * Nova participação submetida
 */
function notifyAdminNovaParticipacao($conn, $nomeUtilizador, $nomeAtividade, $tipoAtividade) {
    $conteudo = '
        <h2>Nova Participação Submetida</h2>
        <p>Um utilizador submeteu prova de participação:</p>
        <div class="info-box">
            <strong>Utilizador:</strong> ' . htmlspecialchars($nomeUtilizador) . '<br>
            <strong>Atividade:</strong> ' . htmlspecialchars($nomeAtividade) . '<br>
            <strong>Tipo:</strong> ' . htmlspecialchars($tipoAtividade) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate('Nova Participação', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Nova Participação de ' . $nomeUtilizador, $html);
}

/**
 * Novo reporte submetido por utilizador
 */
function notifyAdminNovoReporte($conn, $nomeUtilizador, $tipoReporte, $descricao) {
    $tipoLabel = [
        'conteudo_inapropriado' => 'Conteúdo inapropriado',
        'erro' => 'Erro na aplicação',
        'outro' => 'Outro'
    ];

    $label = $tipoLabel[$tipoReporte] ?? ucfirst($tipoReporte);

    $conteudo = '
        <h2>Novo Reporte Submetido</h2>
        <p>Um utilizador submeteu um reporte:</p>
        <div class="info-box">
            <strong>Utilizador:</strong> ' . htmlspecialchars($nomeUtilizador) . '<br>
            <strong>Tipo:</strong> ' . htmlspecialchars($label) . '<br>
            <strong>Descrição:</strong> ' . htmlspecialchars(mb_substr($descricao, 0, 200)) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p style="color: #E65100;"><strong>Ação necessária:</strong> Aceda ao painel para analisar este reporte.</p>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate('Novo Reporte', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Novo Reporte: ' . $label, $html);
}

/**
 * Nova sugestão submetida por utilizador
 */
function notifyAdminNovaSugestao($conn, $nomeUtilizador, $nomeSugestao, $descricao) {
    $conteudo = '
        <h2>Nova Sugestão Submetida</h2>
        <p>Um utilizador submeteu uma sugestão de local:</p>
        <div class="info-box">
            <strong>Utilizador:</strong> ' . htmlspecialchars($nomeUtilizador) . '<br>
            <strong>Nome do local:</strong> ' . htmlspecialchars($nomeSugestao) . '<br>
            <strong>Descrição:</strong> ' . htmlspecialchars(mb_substr($descricao, 0, 200)) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate('Nova Sugestão', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - Nova Sugestão: ' . $nomeSugestao, $html);
}

/**
 * Conteúdo editado por instituição (precisa nova aprovação)
 */
function notifyAdminConteudoEditado($conn, $tipoConteudo, $nomeConteudo, $nomeInstituicao, $alteracoes = []) {
    $tipoLabel = [
        'voluntariado' => 'Voluntariado',
        'evento' => 'Evento',
        'projeto' => 'Projeto Social',
        'donativo' => 'Donativo'
    ];

    $label = $tipoLabel[$tipoConteudo] ?? ucfirst($tipoConteudo);

    $alteracoesHtml = '';
    if (!empty($alteracoes)) {
        $alteracoesHtml = '<div class="info-box" style="margin-top: 12px;">
            <strong>Campos alterados:</strong><br><br>
            <table style="width: 100%; border-collapse: collapse; font-size: 14px;">';
        foreach ($alteracoes as $alt) {
            $alteracoesHtml .= '<tr style="border-bottom: 1px solid #eee;">
                <td style="padding: 6px; font-weight: bold; color: #555;">' . htmlspecialchars($alt['campo']) . '</td>
                <td style="padding: 6px; color: #c62828; text-decoration: line-through;">' . htmlspecialchars(mb_substr($alt['antigo'], 0, 100)) . '</td>
                <td style="padding: 6px; color: #2E7D32; font-weight: 500;">' . htmlspecialchars(mb_substr($alt['novo'], 0, 100)) . '</td>
            </tr>';
        }
        $alteracoesHtml .= '</table></div>';
    }

    $conteudo = '
        <h2>' . $label . ' Editado</h2>
        <p>Uma instituição editou conteúdo já aprovado que <strong style="color: #FF9800;">aguarda nova aprovação</strong>:</p>
        <div class="info-box">
            <strong>Tipo:</strong> ' . $label . '<br>
            <strong>Título:</strong> ' . htmlspecialchars($nomeConteudo) . '<br>
            <strong>Instituição:</strong> ' . htmlspecialchars($nomeInstituicao) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        ' . $alteracoesHtml . '
        <p style="color: #E65100;"><strong>Ação necessária:</strong> Aceda ao painel para aprovar ou rejeitar as alterações.</p>
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate($label . ' Editado - Nova Aprovação', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - ' . $label . ' Editado: ' . $nomeConteudo, $html);
}

/**
 * Conteúdo eliminado por instituição
 */
function notifyAdminConteudoEliminado($conn, $tipoConteudo, $nomeConteudo, $nomeInstituicao, $motivo = '') {
    $tipoLabel = [
        'voluntariado' => 'Voluntariado',
        'evento' => 'Evento',
        'projeto' => 'Projeto Social',
        'donativo' => 'Donativo'
    ];

    $label = $tipoLabel[$tipoConteudo] ?? ucfirst($tipoConteudo);

    $motivoHtml = '';
    if (!empty($motivo)) {
        $motivoHtml = '<div class="info-box" style="margin-top: 12px; border-left: 3px solid #FF9800; padding: 10px;">
            <strong>Motivo da eliminação:</strong><br>
            ' . htmlspecialchars($motivo) . '
        </div>';
    }

    $conteudo = '
        <h2>' . $label . ' Eliminado</h2>
        <p>Uma instituição <strong style="color: #c62828;">eliminou</strong> um conteúdo:</p>
        <div class="info-box">
            <strong>Tipo:</strong> ' . $label . '<br>
            <strong>Título:</strong> ' . htmlspecialchars($nomeConteudo) . '<br>
            <strong>Instituição:</strong> ' . htmlspecialchars($nomeInstituicao) . '<br>
            <strong>Data:</strong> ' . date('d/m/Y H:i') . '
        </div>
        ' . $motivoHtml . '
        <p><a href="' . getPainelUrl() . '" style="display: inline-block; background: #2E7D32; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; font-weight: bold;">Abrir Painel Admin</a></p>';

    $html = emailTemplate($label . ' Eliminado', $conteudo);
    notifyAllAdmins($conn, 'Conecta-te - ' . $label . ' Eliminado: ' . $nomeConteudo, $html);
}

?>
