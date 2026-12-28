<?php
$lifetime = 604800;
session_set_cookie_params($lifetime);
ini_set('session.gc_maxlifetime', $lifetime);
session_start();
if (!isset($_SESSION['admin_id'])) {
    header('Location: admin_login.php');
    exit();
}
$sec = isset($_GET['sec']) ? $_GET['sec'] : 'exportar';
?>
<!DOCTYPE html>
<html lang="pt-PT">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo $sec === 'definicoes' ? 'Definições' : 'Exportar Dados'; ?> - Conecta-te Admin</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --primary-green: #6CB245;
            --dark-green: #4A9428;
            --bg-light: #F5F8F5;
            --bg-white: #FFFFFF;
            --text-dark: #2C3E2E;
            --text-gray: #6B7A6B;
            --border-color: #D4E4D4;
            --shadow: 0 2px 8px rgba(108, 178, 69, 0.1);
            --shadow-hover: 0 4px 16px rgba(108, 178, 69, 0.2);
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #F5F8F5 0%, #E8F3E8 100%);
            color: var(--text-dark);
            min-height: 100vh;
        }
        header {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
            color: white;
            padding: 25px 0;
            box-shadow: var(--shadow);
            margin-bottom: 30px;
        }
        .header-content {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .header-content h1 { font-size: 24px; }
        .header-content a { color: white; text-decoration: none; opacity: 0.9; font-size: 14px; }
        .header-content a:hover { opacity: 1; text-decoration: underline; }
        .container { max-width: 1200px; margin: 0 auto; padding: 0 20px 40px; }
        .card {
            background: var(--bg-white);
            border-radius: 16px;
            padding: 24px;
            box-shadow: var(--shadow);
            margin-bottom: 16px;
            transition: all 0.3s ease;
        }
        .card:hover { box-shadow: var(--shadow-hover); }
        .card h3 { font-size: 16px; margin-bottom: 6px; color: var(--text-dark); }
        .card p { font-size: 13px; color: var(--text-gray); margin-bottom: 12px; }
        .export-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 16px;
            margin-bottom: 30px;
        }
        .btn {
            display: inline-block;
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            text-decoration: none;
            color: white;
        }
        .btn-primary {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
        }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: var(--shadow-hover); }
        .btn-big { font-size: 16px; padding: 14px 28px; }
        .btn-danger { background: #F44336; }
        .btn-danger:hover { background: #D32F2F; }
        .export-card { cursor: pointer; border-left: 4px solid var(--primary-green); }
        .export-card:hover { border-left-color: var(--dark-green); }
        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 12px;
            background: var(--bg-light);
            border-radius: 8px;
            margin-bottom: 8px;
        }
        .info-row span { color: var(--text-gray); }
        .info-row strong { color: var(--text-dark); }
    </style>
</head>
<body>
    <header>
        <div class="header-content">
            <h1><?php echo $sec === 'definicoes' ? 'Definições' : 'Exportar Dados'; ?></h1>
            <a href="painel_admin.php">&larr; Voltar ao Painel</a>
        </div>
    </header>

    <div class="container">

<?php if ($sec === 'exportar'): ?>

        <div class="card" style="margin-bottom: 20px; border-left: 4px solid var(--dark-green);">
            <h3>Relatório Completo</h3>
            <p>
                Exporta um relatório geral com todas as estatísticas, taxas de participação,
                top utilizadores e análise mensal. Ideal para prestação de contas.
            </p>
            <button class="btn btn-primary btn-big" onclick="exportar('relatorio_completo')">
                Exportar Relatório Completo (CSV)
            </button>
        </div>

        <h3 style="margin-bottom: 15px; color: var(--text-gray); font-size: 14px; text-transform: uppercase; letter-spacing: 0.5px;">Exportar por Categoria</h3>
        <div class="export-grid">
            <div class="card export-card" onclick="exportar('utilizadores')">
                <h3>Utilizadores</h3>
                <p>Lista completa com estatísticas individuais (participações, voluntariados, resgates)</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('participacoes')">
                <h3>Participações</h3>
                <p>Todas as participações com estado, pontos atribuídos e validador</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('voluntariados')">
                <h3>Voluntariados</h3>
                <p>Voluntariados com vagas, estados e número de inscritos</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('recompensas')">
                <h3>Recompensas e Resgates</h3>
                <p>Resgates efetuados com pontos gastos e moradas de envio</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('eventos')">
                <h3>Eventos</h3>
                <p>Todos os eventos com datas, localização e público-alvo</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('projetos')">
                <h3>Projetos</h3>
                <p>Lista de projetos com estado e público-alvo</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('donativos')">
                <h3>Donativos</h3>
                <p>Campanhas de donativos com objetivos e valores atuais</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('instituicoes')">
                <h3>Instituições</h3>
                <p>Dados de todas as instituições parceiras (NIF, contactos, tipo, totais de conteúdo)</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('catalogo_recompensas')">
                <h3>Catálogo de Recompensas</h3>
                <p>Lista de recompensas disponíveis com pontos necessários e estado</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('reportes')">
                <h3>Reportes</h3>
                <p>Reportes submetidos por utilizadores e instituições com estado de resolução</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>

            <div class="card export-card" onclick="exportar('sugestoes')">
                <h3>Sugestões</h3>
                <p>Sugestões de novos conteúdos enviadas pelos utilizadores</p>
                <span class="btn btn-primary" style="font-size: 13px;">Exportar CSV</span>
            </div>
        </div>

<?php elseif ($sec === 'definicoes'): ?>

        <div class="card" style="margin-bottom: 16px;">
            <h3>Informações da Sessão</h3>
            <div style="margin-top: 12px;">
                <div class="info-row">
                    <span>Administrador</span>
                    <strong><?php echo htmlspecialchars($_SESSION['admin_nome'] ?? 'Admin'); ?></strong>
                </div>
                <div class="info-row">
                    <span>Email</span>
                    <strong><?php echo htmlspecialchars($_SESSION['admin_email'] ?? ''); ?></strong>
                </div>
                <div class="info-row">
                    <span>Sessão expira em</span>
                    <strong>7 dias</strong>
                </div>
            </div>
        </div>

<?php endif; ?>

    </div>

    <script>
        function exportar(tipo) {
            window.location.href = 'admin_exportar.php?tipo=' + tipo;
        }
    </script>
</body>
</html>
