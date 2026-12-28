<?php
/**
 * CONECTA-TE API - Exportar Dados (CSV)
 */

// Capturar output do api_config (headers JSON/CORS) para não interferir com o CSV
ob_start();
ini_set('display_errors', 0);
$lifetime = 604800;
session_set_cookie_params($lifetime);
ini_set('session.gc_maxlifetime', $lifetime);
session_start();
require_once __DIR__ . '/../api_config.php';
ob_end_clean();

if (!isset($_SESSION['admin_id']) || empty($_SESSION['admin_id'])) {
    header('Location: admin_login.php');
    exit();
}

if (!$conn || $conn->connect_error) {
    header('Content-Type: text/html; charset=UTF-8');
    die('Erro de ligação à base de dados.');
}

$adminNome = $_SESSION['admin_nome'] ?? 'Admin';
$adminEmail = $_SESSION['admin_email'] ?? '';
$tipo = isset($_GET['tipo']) ? $_GET['tipo'] : '';
$timestamp = date('Y-m-d_H-i');

function startCSV($filename) {
    global $timestamp;
    if (ob_get_level()) ob_end_clean();
    header_remove();
    header('Content-Type: text/csv; charset=UTF-8');
    header('Content-Disposition: attachment; filename="' . $filename . '_' . $timestamp . '.csv"');
    header('Cache-Control: no-cache, no-store, must-revalidate');
    header('Pragma: no-cache');
    header('Expires: 0');
    echo "\xEF\xBB\xBF";
    echo "sep=;\n";
    return fopen('php://output', 'w');
}

function q($conn, $sql) {
    $r = $conn->query($sql);
    if ($r === false) {
        error_log("EXPORT SQL ERROR: " . $conn->error . " | SQL: " . $sql);
    }
    return ($r !== false) ? $r : null;
}

function qc($conn, $sql) {
    $r = q($conn, $sql);
    if ($r && $row = $r->fetch_assoc()) {
        return isset($row['c']) ? $row['c'] : '0';
    }
    return '0';
}

switch ($tipo) {

    case 'utilizadores':
        $out = startCSV('utilizadores');
        fputcsv($out, ['ID', 'Nome', 'Email', 'Tipo', 'Telefone', 'Morada', 'Data Nascimento', 'Pontos', 'Data Registo', 'Participações', 'Voluntariados Inscritos', 'Recompensas Resgatadas'], ';');
        $result = q($conn, "SELECT u.id, u.nome, u.email, u.tipo, u.telefone, u.morada, u.data_nascimento, u.pontos, u.data_criacao,
            (SELECT COUNT(*) FROM participacoes p WHERE p.id_utilizador = u.id) as tp,
            (SELECT COUNT(*) FROM participacoes pv WHERE pv.id_utilizador = u.id AND pv.tipo = 'voluntariado') as tv,
            (SELECT COUNT(*) FROM utilizadores_recompensas ur WHERE ur.id_utilizador = u.id) as tr
            FROM utilizadores u WHERE u.tipo != 'admin' ORDER BY u.id");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome'], $r['email'], $r['tipo'], $r['telefone']??'', $r['morada']??'', $r['data_nascimento']??'', $r['pontos'], $r['data_criacao'], $r['tp'], $r['tv'], $r['tr']], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'participacoes':
        $out = startCSV('participacoes');
        fputcsv($out, ['ID', 'Utilizador', 'Email', 'Tipo', 'Nome Atividade', 'Data Participação', 'Descrição', 'Estado', 'Pontos a Atribuir', 'Data Submissão', 'Data Validação', 'Observações Admin'], ';');
        $result = q($conn, "SELECT p.id, p.tipo, p.nome_atividade, p.data_participacao, p.descricao_atividade, p.estado, p.pontos_atribuir, p.data_submissao, p.data_validacao, p.observacoes_admin, u.nome as un, u.email as ue
            FROM participacoes p LEFT JOIN utilizadores u ON p.id_utilizador = u.id ORDER BY p.data_submissao DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['un']??'', $r['ue']??'', $r['tipo']??'', $r['nome_atividade']??'', $r['data_participacao']??'', $r['descricao_atividade']??'', $r['estado']??'', $r['pontos_atribuir']??'0', $r['data_submissao']??'', $r['data_validacao']??'', $r['observacoes_admin']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'voluntariados':
        $out = startCSV('voluntariados');
        fputcsv($out, ['ID', 'Nome', 'Descrição', 'Localização', 'Tipo', 'Categoria', 'Data Início', 'Data Fim', 'Vagas Disponíveis', 'Vagas Totais', 'Estado', 'Inscritos'], ';');
        $result = q($conn, "SELECT v.*, (SELECT COUNT(*) FROM participacoes p WHERE p.id_atividade = v.id AND p.tipo = 'voluntariado') as ti FROM voluntariados v ORDER BY v.id DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['descricao']??'', $r['localizacao']??'', $r['tipo']??'', $r['categoria']??'', $r['data_inicio']??'', $r['data_fim']??'', $r['vagas_disponiveis']??'', $r['vagas_totais']??'', $r['estado']??'', $r['ti']], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'recompensas':
        $out = startCSV('recompensas_resgates');
        fputcsv($out, ['ID Resgate', 'Recompensa', 'Pontos Necessários', 'Utilizador', 'Email', 'Data Resgate'], ';');
        $result = q($conn, "SELECT ur.id, ur.data_resgate, rec.nome as rn, rec.pontos_necessarios as rp, u.nome as un, u.email as ue FROM utilizadores_recompensas ur LEFT JOIN recompensas rec ON ur.id_recompensa = rec.id LEFT JOIN utilizadores u ON ur.id_utilizador = u.id ORDER BY ur.id DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['rn']??'', $r['rp']??'', $r['un']??'', $r['ue']??'', $r['data_resgate']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'eventos':
        $out = startCSV('eventos');
        fputcsv($out, ['ID', 'Nome', 'Descrição', 'Data', 'Hora', 'Localização', 'Tipo', 'Pago', 'Preço', 'Status', 'Criado Em'], ';');
        $result = q($conn, "SELECT * FROM eventos ORDER BY id DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['descricao']??'', $r['data']??'', $r['hora']??'', $r['localizacao']??'', $r['tipo']??'', $r['evento_pago']?'Sim':'Não', $r['preco']??'', $r['status']??'', $r['data_criacao']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'projetos':
        $out = startCSV('projetos');
        fputcsv($out, ['ID', 'Nome', 'Descrição', 'Localização', 'Tipo', 'Estado', 'Público-Alvo', 'Destinatário', 'Data Início', 'Data Fim', 'Organização', 'Criado Em'], ';');
        $result = q($conn, "SELECT * FROM projetos ORDER BY id DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['descricao']??'', $r['localizacao']??'', $r['tipo']??'', $r['estado']??'', $r['publico_alvo']??'', $r['destinatario']??'', $r['data_inicio']??'', $r['data_fim']??'', $r['organizacao']??'', $r['data_criacao']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'donativos':
        $out = startCSV('donativos');
        fputcsv($out, ['ID', 'Nome', 'Descrição', 'Organização', 'Localização', 'Tipo', 'Categoria', 'Estado', 'Itens Precisos', 'Como Doar', 'Horário Receção', 'Contacto Email', 'Contacto Telefone', 'Público-Alvo', 'Criado Em'], ';');
        $result = q($conn, "SELECT * FROM donativos ORDER BY id DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['descricao']??'', $r['organizacao']??'', $r['localizacao']??'', $r['tipo']??'', $r['categoria']??'', $r['estado']??'', $r['itens_precisos']??'', $r['como_doar']??'', $r['horario_recepcao']??'', $r['contacto_email']??'', $r['contacto_telefone']??'', $r['publico_alvo']??'', $r['criado_em']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'relatorio_completo':
        $out = startCSV('relatorio_completo');

        fputcsv($out, ['=== RELATÓRIO GERAL CONECTA-TE ==='], ';');
        fputcsv($out, ['Data de exportação', date('Y-m-d H:i:s')], ';');
        fputcsv($out, ['Exportado por', $adminNome . ' (' . $adminEmail . ')'], ';');
        fputcsv($out, [], ';');

        fputcsv($out, ['=== ESTATÍSTICAS ==='], ';');
        fputcsv($out, ['Métrica', 'Valor'], ';');

        $metricas = [
            'Total Utilizadores' => "SELECT COUNT(*) as c FROM utilizadores WHERE tipo != 'admin'",
            'Beneficiários' => "SELECT COUNT(*) as c FROM utilizadores WHERE tipo = 'beneficiario'",
            'Ajudantes' => "SELECT COUNT(*) as c FROM utilizadores WHERE tipo = 'ajudante'",
            'Híbridos' => "SELECT COUNT(*) as c FROM utilizadores WHERE tipo = 'hibrido'",
            'Total Eventos' => "SELECT COUNT(*) as c FROM eventos",
            'Total Voluntariados' => "SELECT COUNT(*) as c FROM voluntariados",
            'Total Projetos' => "SELECT COUNT(*) as c FROM projetos",
            'Total Donativos' => "SELECT COUNT(*) as c FROM donativos",
            'Total Participações' => "SELECT COUNT(*) as c FROM participacoes",
            'Participações Pendentes' => "SELECT COUNT(*) as c FROM participacoes WHERE estado = 'pendente'",
            'Participações Aprovadas' => "SELECT COUNT(*) as c FROM participacoes WHERE estado = 'aprovada'",
            'Participações Rejeitadas' => "SELECT COUNT(*) as c FROM participacoes WHERE estado = 'rejeitada'",
            'Total Inscrições Voluntariado' => "SELECT COUNT(*) as c FROM participacoes WHERE tipo = 'voluntariado'",
            'Total Resgates Recompensas' => "SELECT COUNT(*) as c FROM utilizadores_recompensas",
            'Total Pontos Distribuídos' => "SELECT COALESCE(SUM(pontos_atribuir), 0) as c FROM participacoes WHERE estado = 'aprovada'",
        ];

        foreach ($metricas as $label => $sql) {
            fputcsv($out, [$label, qc($conn, $sql)], ';');
        }

        fputcsv($out, [], ';');

        $totalUsers = (int)qc($conn, "SELECT COUNT(*) as c FROM utilizadores WHERE tipo != 'admin'");
        $usersParticipar = (int)qc($conn, "SELECT COUNT(DISTINCT id_utilizador) as c FROM participacoes");
        $usersVoluntariado = (int)qc($conn, "SELECT COUNT(DISTINCT id_utilizador) as c FROM participacoes WHERE tipo = 'voluntariado'");
        $taxaP = $totalUsers > 0 ? round(($usersParticipar / $totalUsers) * 100, 1) : 0;
        $taxaV = $totalUsers > 0 ? round(($usersVoluntariado / $totalUsers) * 100, 1) : 0;

        fputcsv($out, ['=== TAXAS ==='], ';');
        fputcsv($out, ['Taxa de Participação (%)', $taxaP . '%'], ';');
        fputcsv($out, ['Taxa de Voluntariado (%)', $taxaV . '%'], ';');
        fputcsv($out, [], ';');

        fputcsv($out, ['=== TOP 10 UTILIZADORES POR PONTOS ==='], ';');
        fputcsv($out, ['Nome', 'Email', 'Tipo', 'Pontos'], ';');
        $top = q($conn, "SELECT nome, email, tipo, pontos FROM utilizadores WHERE tipo != 'admin' ORDER BY pontos DESC LIMIT 10");
        if ($top) { while ($r = $top->fetch_assoc()) {
            fputcsv($out, [$r['nome'], $r['email'], $r['tipo'], $r['pontos']], ';');
        }}

        fputcsv($out, [], ';');
        fputcsv($out, ['=== PARTICIPAÇÕES ÚLTIMOS 6 MESES ==='], ';');
        fputcsv($out, ['Mês', 'Total', 'Aprovadas', 'Rejeitadas', 'Pendentes'], ';');
        for ($i = 5; $i >= 0; $i--) {
            $m = date('Y-m', strtotime("-{$i} months"));
            $ini = $m . '-01';
            $fim = date('Y-m-t', strtotime($ini)) . ' 23:59:59';
            $t = qc($conn, "SELECT COUNT(*) as c FROM participacoes WHERE data_submissao BETWEEN '$ini' AND '$fim'");
            $a = qc($conn, "SELECT COUNT(*) as c FROM participacoes WHERE estado='aprovada' AND data_submissao BETWEEN '$ini' AND '$fim'");
            $rj = qc($conn, "SELECT COUNT(*) as c FROM participacoes WHERE estado='rejeitada' AND data_submissao BETWEEN '$ini' AND '$fim'");
            $p = qc($conn, "SELECT COUNT(*) as c FROM participacoes WHERE estado='pendente' AND data_submissao BETWEEN '$ini' AND '$fim'");
            fputcsv($out, [$m, $t, $a, $rj, $p], ';');
        }

        fclose($out);
        $conn->close();
        exit();

    case 'instituicoes':
        $out = startCSV('instituicoes');
        fputcsv($out, ['ID', 'Nome', 'Email', 'Telefone', 'Tipo', 'NIF', 'Nome Responsável', 'Email Responsável', 'Telefone Responsável', 'Morada', 'Website', 'Áreas de Atuação', 'Ativo', 'Total Eventos', 'Total Voluntariados', 'Total Projetos', 'Total Donativos', 'Data Criação'], ';');
        $result = q($conn, "SELECT i.id, i.nome, i.email, i.telefone, i.tipo_instituicao, i.nif, i.nome_responsavel, i.email_responsavel, i.telefone_responsavel, i.morada, i.website, i.areas_atuacao, i.ativo, i.criado_em,
            (SELECT COUNT(*) FROM eventos WHERE instituicao_id = i.id) as total_eventos,
            (SELECT COUNT(*) FROM voluntariados WHERE instituicao_id = i.id) as total_voluntariados,
            (SELECT COUNT(*) FROM projetos WHERE instituicao_id = i.id) as total_projetos,
            (SELECT COUNT(*) FROM donativos WHERE instituicao_id = i.id) as total_donativos
            FROM instituicoes i ORDER BY i.criado_em DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['email']??'', $r['telefone']??'', $r['tipo_instituicao']??'', $r['nif']??'', $r['nome_responsavel']??'', $r['email_responsavel']??'', $r['telefone_responsavel']??'', $r['morada']??'', $r['website']??'', $r['areas_atuacao']??'', $r['ativo'] ? 'Sim' : 'Não', $r['total_eventos'], $r['total_voluntariados'], $r['total_projetos'], $r['total_donativos'], $r['criado_em']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'catalogo_recompensas':
        $out = startCSV('catalogo_recompensas');
        fputcsv($out, ['ID', 'Nome', 'Descrição', 'Categoria', 'Pontos Necessários', 'Disponível', 'Total Resgates'], ';');
        $result = q($conn, "SELECT r.id, r.nome, r.descricao, r.categoria, r.pontos_necessarios, r.disponivel,
            (SELECT COUNT(*) FROM utilizadores_recompensas ur WHERE ur.id_recompensa = r.id) as total_resgates
            FROM recompensas r ORDER BY r.pontos_necessarios ASC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['nome']??'', $r['descricao']??'', $r['categoria']??'', $r['pontos_necessarios']??'0', $r['disponivel'] ? 'Sim' : 'Não', $r['total_resgates']], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'reportes':
        $out = startCSV('reportes');
        fputcsv($out, ['ID', 'Origem', 'Tipo', 'Descrição', 'Tipo Conteúdo', 'ID Conteúdo', 'Estado', 'Notas Admin', 'Nome Autor', 'Email Autor', 'Data'], ';');
        $result = q($conn, "SELECT r.id, r.origem, r.tipo, r.descricao, r.tipo_conteudo, r.id_conteudo, r.estado, r.notas_admin, r.criado_em,
            COALESCE(u.nome, i.nome) as autor_nome,
            COALESCE(u.email, i.email) as autor_email
            FROM reportes r
            LEFT JOIN utilizadores u ON r.id_utilizador = u.id
            LEFT JOIN instituicoes i ON r.id_instituicao = i.id
            ORDER BY r.criado_em DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['origem']??'', $r['tipo']??'', $r['descricao']??'', $r['tipo_conteudo']??'', $r['id_conteudo']??'', $r['estado']??'', $r['notas_admin']??'', $r['autor_nome']??'', $r['autor_email']??'', $r['criado_em']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    case 'sugestoes':
        $out = startCSV('sugestoes');
        fputcsv($out, ['ID', 'Tipo', 'Nome', 'Descrição', 'Localização', 'Website', 'Estado', 'Notas Admin', 'Utilizador', 'Email', 'Data'], ';');
        $result = q($conn, "SELECT s.id, s.tipo, s.nome, s.descricao, s.localizacao, s.website, s.estado, s.notas_admin, s.criado_em, u.nome as un, u.email as ue
            FROM sugestoes s LEFT JOIN utilizadores u ON s.id_utilizador = u.id ORDER BY s.criado_em DESC");
        if ($result) { while ($r = $result->fetch_assoc()) {
            fputcsv($out, [$r['id'], $r['tipo']??'', $r['nome']??'', $r['descricao']??'', $r['localizacao']??'', $r['website']??'', $r['estado']??'', $r['notas_admin']??'', $r['un']??'', $r['ue']??'', $r['criado_em']??''], ';');
        }}
        fclose($out);
        $conn->close();
        exit();

    default:
        header('Content-Type: text/html; charset=UTF-8');
        echo '<p>Tipo inválido.</p><a href="admin_ferramentas.php?sec=exportar">Voltar</a>';
}

$conn->close();
