<?php
$lifetime = 604800;
session_set_cookie_params($lifetime);
ini_set('session.gc_maxlifetime', $lifetime);
session_start();
if (!isset($_SESSION['admin_id'])) {
    header('Location: admin_login.php');
    exit();
}
?>
<!DOCTYPE html>
<html lang="pt-PT">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Painel Admin - Conecta-te</title>
    <link rel="shortcut icon" href="data:,">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        :root {
            --primary-green: #6CB245;
            --light-green: #A8D587;
            --dark-green: #4A9428;
            --bg-light: #F5F8F5;
            --bg-white: #FFFFFF;
            --text-dark: #2C3E2E;
            --text-gray: #6B7A6B;
            --border-color: #D4E4D4;
            --success: #4CAF50;
            --warning: #FF9800;
            --error: #F44336;
            --shadow: 0 2px 8px rgba(108, 178, 69, 0.1);
            --shadow-hover: 0 4px 16px rgba(108, 178, 69, 0.2);
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #F5F8F5 0%, #E8F3E8 100%);
            color: var(--text-dark);
            min-height: 100vh;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }

        header {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
            color: white;
            padding: 30px 0;
            box-shadow: var(--shadow);
            margin-bottom: 30px;
        }

        .header-content {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .logo-icon {
    width: 50px;
    height: 50px;
    background: rgba(255, 255, 255, 0.2);
    border-radius: 16px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 28px;
        }

        .logo-text h1 {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 5px;
        }

        .logo-text p {
            font-size: 14px;
            opacity: 0.9;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
            background: rgba(255, 255, 255, 0.15);
            padding: 12px 20px;
            border-radius: 8px;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            background: var(--light-green);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: var(--dark-green);
        }

        .tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 30px;
            overflow-x: auto;
            padding-bottom: 10px;
        }

        .tab {
            padding: 12px 24px;
            background: var(--bg-white);
            border: 2px solid var(--border-color);
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 600;
            color: var(--text-gray);
            white-space: nowrap;
            position: relative;
        }

        .tab:hover {
            border-color: var(--primary-green);
            transform: translateY(-2px);
        }

        .tab.active {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
            color: white;
            border-color: var(--dark-green);
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: var(--bg-white);
            padding: 25px;
            border-radius: 10px;
            box-shadow: var(--shadow);
            transition: all 0.3s ease;
            border-left: 4px solid var(--primary-green);
        }

        .stat-card:hover {
            box-shadow: var(--shadow-hover);
            transform: translateY(-4px);
        }

        .stat-label {
            color: var(--text-gray);
            font-size: 14px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 10px;
        }

        .stat-value {
            font-size: 36px;
            font-weight: 700;
            color: var(--primary-green);
            margin-bottom: 5px;
        }

        .stat-change {
            font-size: 13px;
            color: var(--text-gray);
        }

        .card {
            background: var(--bg-white);
            border-radius: 10px;
            padding: 25px;
            box-shadow: var(--shadow);
            margin-bottom: 20px;
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid var(--border-color);
        }

        .card-title {
            font-size: 20px;
            font-weight: 700;
            color: var(--text-dark);
        }

        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 14px;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-hover);
        }

        .btn-secondary {
            background: var(--bg-light);
            color: var(--text-dark);
        }

        .btn-secondary:hover {
            background: var(--border-color);
        }

        .btn-success {
            background: var(--success);
            color: white;
        }

        .btn-success:hover {
            background: #388E3C;
            transform: translateY(-2px);
        }

        .btn-danger {
            background: var(--error);
            color: white;
        }

        .btn-danger:hover {
            background: #D32F2F;
            transform: translateY(-2px);
        }

        .search-bar {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }

        .search-input {
            flex: 1;
            padding: 12px 20px;
            border: 2px solid var(--border-color);
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s ease;
        }

        .search-input:focus {
            outline: none;
            border-color: var(--primary-green);
        }

        .table {
            width: 100%;
            border-collapse: collapse;
        }

        .table th {
            background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
            font-size: 14px;
        }

        .table th:first-child {
            border-top-left-radius: 8px;
        }

        .table th:last-child {
            border-top-right-radius: 8px;
        }

        .table td {
            padding: 15px;
            border-bottom: 1px solid var(--border-color);
        }

        .table tr:hover {
            background: var(--bg-light);
        }

        .badge {
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            display: inline-block;
        }

        .badge-success {
            background: #E8F5E9;
            color: var(--success);
        }

        .badge-warning {
            background: #FFF3E0;
            color: var(--warning);
        }

        .badge-info {
            background: #E3F2FD;
            color: #2196F3;
        }

        .badge-danger {
            background: #FFEBEE;
            color: var(--error);
        }

        .badge-primary {
            background: #cfe2ff;
            color: #084298;
        }

        .action-buttons {
            display: flex;
            gap: 8px;
        }

        .btn-icon {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
            font-size: 16px;
        }

        .btn-icon:hover {
            transform: scale(1.1);
        }

        .btn-edit {
            background: #E8F5E9;
            color: #6CB245;
        }

        .btn-delete {
            background: #FFEBEE;
            color: var(--error);
        }

        .btn-view {
            background: var(--primary-green);
            color: white;
            padding: 8px 15px;
            border-radius: 6px;
            font-weight: 600;
        }

        .btn-view:hover {
            background: var(--dark-green);
        }

        .loading {
            text-align: center;
            padding: 40px;
            color: var(--text-gray);
        }

        .loading-spinner {
            width: 40px;
            height: 40px;
            border: 4px solid var(--border-color);
            border-top-color: var(--primary-green);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }

        .error-message, .empty-message {
            text-align: center;
            padding: 40px;
            color: var(--text-gray);
        }

        .error-message {
            color: var(--error);
        }

        /* MODAIS */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.6);
            z-index: 1000;
            backdrop-filter: blur(4px);
            animation: fadeIn 0.3s ease;
        }

        .modal-overlay.active {
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .modal {
            background: white;
            border-radius: 10px;
            padding: 30px;
            max-width: 800px;
            width: 90%;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            animation: slideUp 0.3s ease;
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid var(--border-color);
        }

        .modal-title {
            font-size: 24px;
            font-weight: 700;
            color: var(--text-dark);
        }

        .modal-close {
            width: 36px;
            height: 36px;
            border: none;
            background: var(--bg-light);
            border-radius: 8px;
            cursor: pointer;
            font-size: 20px;
            color: var(--text-gray);
            transition: all 0.3s ease;
        }

        .modal-close:hover {
            background: var(--error);
            color: white;
            transform: rotate(90deg);
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            font-size: 14px;
        }

        .form-input, .form-select, .form-textarea {
            width: 100%;
            padding: 12px 16px;
            border: 2px solid var(--border-color);
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s ease;
            font-family: inherit;
        }

        .form-textarea {
            min-height: 100px;
            resize: vertical;
        }

        .form-input:focus, .form-select:focus, .form-textarea:focus {
            outline: none;
            border-color: var(--primary-green);
        }

        .form-input:disabled {
            background: var(--bg-light);
            cursor: not-allowed;
        }

        .checkbox-group {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 12px;
            background: var(--bg-light);
            border-radius: 8px;
            cursor: pointer;
            transition: background 0.3s ease;
        }

        .checkbox-group:hover {
            background: var(--border-color);
        }

        .checkbox-group input[type="checkbox"] {
            width: 20px;
            height: 20px;
            cursor: pointer;
        }

        .checkbox-group label {
            cursor: pointer;
            font-weight: 600;
            color: var(--text-dark);
            margin: 0;
        }

        .modal-buttons {
            display: flex;
            gap: 12px;
            margin-top: 25px;
            justify-content: flex-end;
        }

        .alert {
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: 500;
        }

        .alert-success {
            background: #E8F5E9;
            color: var(--success);
            border: 2px solid var(--success);
        }

        .alert-error {
            background: #FFEBEE;
            color: var(--error);
            border: 2px solid var(--error);
        }

        .delete-warning {
            background: #FFF3E0;
            border: 2px solid var(--warning);
            padding: 16px;
            border-radius: 8px;
            margin-bottom: 20px;
        }

        .delete-warning strong {
            display: block;
            color: var(--warning);
            margin-bottom: 8px;
            font-size: 16px;
        }

        /* Estilos específicos para participações */
        .detail-grid {
            display: grid;
            gap: 20px;
            margin-bottom: 25px;
        }

        .detail-item {
            border-bottom: 1px solid var(--border-color);
            padding-bottom: 15px;
        }

        .detail-label {
            font-weight: 600;
            color: var(--primary-green);
            margin-bottom: 5px;
        }

        .detail-value {
            color: #333;
            font-size: 1.05em;
        }

        .photo-container {
            margin: 25px 0;
            text-align: center;
        }

        .photo-container img {
            max-width: 100%;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .validation-section {
            background: var(--bg-light);
            padding: 25px;
            border-radius: 10px;
            margin-top: 25px;
        }

        .validation-section h3 {
            color: var(--primary-green);
            margin-bottom: 15px;
        }

        .btn-approve {
            background: #28a745;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
        }

        .btn-approve:hover {
            background: #218838;
            transform: translateY(-2px);
        }

        .btn-reject {
            background: #dc3545;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
        }

        .btn-reject:hover {
            background: #c82333;
            transform: translateY(-2px);
        }

        .btn-cancel {
            background: #6c757d;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
        }

        .btn-cancel:hover {
            background: #5a6268;
        }

        /* === SISTEMA DE PAGINAÇÃO === */
.pagination-container {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 25px;
    padding-top: 20px;
    border-top: 2px solid var(--border-color);
}

.pagination-info {
    color: var(--text-gray);
    font-size: 14px;
    font-weight: 500;
}

.pagination {
    display: flex;
    gap: 8px;
    align-items: center;
}

.pagination button {
    min-width: 36px;
    height: 36px;
    padding: 8px 12px;
    border: 2px solid var(--border-color);
    background: white;
    border-radius: 8px;
    cursor: pointer;
    transition: all 0.3s ease;
    font-weight: 600;
    color: var(--text-dark);
}

.pagination button:hover:not(:disabled) {
    border-color: var(--primary-green);
    background: var(--bg-light);
    transform: translateY(-2px);
}

.pagination button.active {
    background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%);
    color: white;
    border-color: var(--primary-green);
}

.pagination button:disabled {
    opacity: 0.4;
    cursor: not-allowed;
    background: var(--bg-light);
}

.pagination .dots {
    padding: 0 5px;
    color: var(--text-gray);
}

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }

            .header-content {
                flex-direction: column;
                gap: 20px;
            }

            .table {
                font-size: 12px;
            }

            .table th, .table td {
                padding: 10px;
            }

            .modal {
                width: 95%;
                padding: 20px;
            }
        }
    </style>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
</head>
<body>
    <header>
        <div class="header-content">
            <div class="logo">
    <div class="logo-icon">
        <img src="../assets/images/logo.png" alt="Conecta-te Logo" style="width: 100%; height: 100%; object-fit: contain; border-radius: 5px;">
    </div>
    <div class="logo-text">
        <h1>Conecta-te</h1>
        <p>Painel de Administração</p>
    </div>
</div>
            <div class="user-info" style="cursor: pointer; position: relative;" onclick="toggleAdminMenu()">
                <div class="user-avatar">A</div>
                <div>
                    <strong id="admin-name">Administrador</strong>
                    <p style="font-size: 12px; opacity: 0.9;">Admin</p>
                </div>
                <span style="margin-left: 8px; font-size: 10px;">&#9660;</span>
                <div id="admin-dropdown" style="display:none; position:absolute; top:100%; right:0; margin-top:8px; background:white; border-radius:8px; box-shadow:0 4px 20px rgba(0,0,0,0.15); min-width:200px; z-index:1000; overflow:hidden;">
                    <a href="admin_ferramentas.php?sec=exportar" style="display:block; padding:12px 18px; color:var(--text-dark); text-decoration:none; font-size:14px; border-bottom:1px solid #eee;">Exportar Dados</a>
                    <a href="admin_ferramentas.php?sec=definicoes" style="display:block; padding:12px 18px; color:var(--text-dark); text-decoration:none; font-size:14px; border-bottom:1px solid #eee;">Definições</a>
                    <a href="admin_logout.php" onclick="return confirm('Terminar sessão?')" style="display:block; padding:12px 18px; color:var(--error); text-decoration:none; font-size:14px; font-weight:600;">Terminar Sessão</a>
                </div>
            </div>
        </div>
    </header>

    <div class="container">
        <div class="tabs">
            <div class="tab active" onclick="showTab('dashboard')">Dashboard</div>
            <div class="tab" onclick="showTab('utilizadores')">Utilizadores</div>
            <div class="tab" onclick="showTab('eventos')">Eventos</div>
            <div class="tab" onclick="showTab('voluntariados')">Voluntariados</div>
            <div class="tab" onclick="showTab('projetos')">Projetos</div>
            <div class="tab" onclick="showTab('donativos')">Donativos</div>
            <div class="tab" onclick="showTab('participacoes')">Participações</div>
            <div class="tab" onclick="showTab('instituicoes')">Instituições</div>
            <div class="tab" onclick="showTab('sugestoes')">Sugestões</div>
            <div class="tab" onclick="showTab('reportes')">Reportes</div>
            <div class="tab" onclick="showTab('recompensas')">Recompensas</div>
            <div class="tab" onclick="showTab('resgates')">Resgates</div>
        </div>

        <!-- Dashboard Tab -->
        <div id="dashboard-tab" class="tab-content active">
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-label">Total Utilizadores</div>
                    <div class="stat-value" id="total-users">0</div>
                    <div class="stat-change">↑ Novos este mês: <span id="new-users">0</span></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Eventos Ativos</div>
                    <div class="stat-value" id="active-events">0</div>
                    <div class="stat-change">Em curso</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Voluntariados Ativos</div>
                    <div class="stat-value" id="active-volunteering">0</div>
                    <div class="stat-change">Projetos ativos: <span id="active-projects">0</span></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Participações</div>
                    <div class="stat-value" id="total-participations">0</div>
                    <div class="stat-change">Pendentes: <span id="participations-pending">0</span></div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Utilizadores Mais Ativos</h2>
                </div>
                <div id="top-users">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar dados...
                    </div>
                </div>
            </div>
        </div>

        <!-- Utilizadores Tab -->
        <div id="utilizadores-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Utilizadores</h2>
                </div>
                <div class="search-bar">
                    <input type="text" class="search-input" placeholder="Pesquisar utilizadores..." id="search-users">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-user-type">
                        <option value="">Todos os tipos</option>
                        <option value="beneficiario">Beneficiário</option>
                        <option value="ajudante">Ajudante</option>
                        <option value="hibrido">Híbrido</option>
                    </select>
                </div>
                <div id="users-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar utilizadores...
                    </div>
                </div>
            </div>
        </div>

        <!-- Eventos Tab -->
        <div id="eventos-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Eventos</h2>
                    <button class="btn btn-primary" onclick="openCreateEventModal()">+ Novo Evento</button>
                </div>
                <div class="search-bar">
                    <input type="text" class="search-input" placeholder="Pesquisar eventos..." id="search-events">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-event-category">
                        <option value="">Todas categorias</option>
                        <option value="cultural">Cultural</option>
                        <option value="desportivo">Desportivo</option>
                        <option value="social">Social</option>
                        <option value="educacional">Educacional</option>
                        <option value="ambiental">Ambiental</option>
                        <option value="solidario">Solidário</option>
                    </select>
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-event-status">
                        <option value="">Todos os estados</option>
                        <option value="ativos">Ativos</option>
                        <option value="passados">Passados</option>
                    </select>
                </div>
                <div id="events-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar eventos...
                    </div>
                </div>
            </div>
        </div>

<!-- Modal Criar Voluntariado -->
<div class="modal-overlay" id="modal-create-voluntariado">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Criar Novo Voluntariado</h3>
            <button class="modal-close" onclick="closeModal('modal-create-voluntariado')">✕</button>
        </div>

        <div id="create-voluntariado-alert"></div>

        <form id="form-create-voluntariado" onsubmit="submitCreateVoluntariado(event)" autocomplete="off">
            <div class="form-group">
                <label class="form-label">Nome do Voluntariado *</label>
                <input type="text" class="form-input" id="create-vol-nome" required placeholder="Ex: Apoio em Lar de Idosos">
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="create-vol-descricao" required placeholder="Descreva detalhadamente o voluntariado..."></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="create-vol-descricao-curta" maxlength="200" placeholder="Resumo breve (máx. 200 caracteres)">
                <small style="color: var(--text-gray); font-size: 12px;">Aparece nas listagens</small>
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="create-vol-localizacao" required placeholder="Ex: Rua das Flores, Porto">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Tipo *</label>
                    <select class="form-select" id="create-vol-tipo" required>
                        <option value="">Selecione o tipo</option>
                        <option value="pontual">Pontual</option>
                        <option value="recorrente">Recorrente</option>
                        <option value="online">Online</option>
                        <option value="presencial">Presencial</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Categoria *</label>
                    <select class="form-select" id="create-vol-categoria" required onchange="toggleCreateCategoriaOutro()">
                        <option value="">Selecione a categoria</option>
                        <option value="apoio_social">Apoio Social</option>
                        <option value="ambiente">Ambiente</option>
                        <option value="educacao">Educação</option>
                        <option value="saude">Saúde</option>
                        <option value="animais">Animais</option>
                        <option value="outro">Outro (escrever manualmente)</option>
                    </select>
                </div>
            </div>

            <div class="form-group" id="create-categoria-outro-group" style="display: none;">
                <label class="form-label">Escreva a Categoria *</label>
                <input type="text" class="form-input" id="create-vol-categoria-outro" placeholder="Ex: Cultura, Desporto, Arte...">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Data Início</label>
                    <input type="date" class="form-input" id="create-vol-data-inicio">
                </div>

                <div class="form-group">
                    <label class="form-label">Data Fim</label>
                    <input type="date" class="form-input" id="create-vol-data-fim">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Horário</label>
                <input type="text" class="form-input" id="create-vol-horario" placeholder="Ex: Sábados 9h-13h">
            </div>

            <div class="form-group">
                <label class="form-label">Duração Estimada</label>
                <input type="text" class="form-input" id="create-vol-duracao" placeholder="Ex: 4 horas, 1 dia, 3 meses">
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="create-vol-organizacao" required placeholder="Ex: Santa Casa da Misericórdia">
            </div>

            <div class="form-group">
                <label class="form-label">Responsável</label>
                <input type="text" class="form-input" id="create-vol-responsavel" placeholder="Nome do responsável pelo voluntariado">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto</label>
                    <input type="email" class="form-input" id="create-vol-email" placeholder="voluntariado@exemplo.pt">
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="create-vol-telefone" placeholder="+351 912 345 678">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Website</label>
                <input type="url" class="form-input" id="create-vol-website" placeholder="https://exemplo.com">
            </div>

            <div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="create-vol-imagem-url" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app (recomendado: 800x400px)</small>
</div>

            <div class="form-group">
                <label class="form-label">Requisitos</label>
                <textarea class="form-textarea" id="create-vol-requisitos" placeholder="Requisitos necessários para participar"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Benefícios</label>
                <textarea class="form-textarea" id="create-vol-beneficios" placeholder="Benefícios oferecidos aos voluntários"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Tarefas a Realizar</label>
                <textarea class="form-textarea" id="create-vol-tarefas" placeholder="Descrição das tarefas que o voluntário irá realizar"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Experiência Necessária</label>
                <select class="form-select" id="create-vol-experiencia">
                    <option value="nenhuma">Nenhuma</option>
                    <option value="basica">Básica</option>
                    <option value="intermediaria">Intermediária</option>
                    <option value="avancada">Avançada</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">Destinado a *</label>
                <select class="form-select" id="create-vol-publico-alvo" required>
                    <option value="todos">Todos (Ajudantes e Beneficiários)</option>
                    <option value="ajudante">Apenas Ajudantes</option>
                    <option value="beneficiario">Apenas Beneficiários</option>
                </select>
                <small style="color: var(--text-gray); font-size: 12px;">Define que tipo de utilizadores podem ver este voluntariado na app</small>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="create-vol-estado">
                    <option value="ativo">Ativo</option>
                    <option value="concluido">Concluído</option>
                    <option value="cancelado">Cancelado</option>
                    <option value="suspenso">Suspenso</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">Pontos de Voluntariado</label>
                <input type="number" class="form-input" id="create-vol-pontos" min="0" value="20" placeholder="20">
                <small style="color: var(--text-gray); font-size: 12px;">Pontos atribuídos ao completar este voluntariado</small>
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-create-voluntariado')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Criar Voluntariado
                </button>
            </div>
        </form>
    </div>
</div>

    <!-- Modal Editar Voluntariado -->
<div class="modal-overlay" id="modal-edit-voluntariado">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Editar Voluntariado</h3>
            <button class="modal-close" onclick="closeModal('modal-edit-voluntariado')">✕</button>
        </div>

        <div id="edit-voluntariado-alert"></div>

        <form id="form-edit-voluntariado" onsubmit="submitEditVoluntariado(event)" autocomplete="off">
            <input type="hidden" id="edit-vol-id">

            <div class="form-group">
                <label class="form-label">Nome do Voluntariado *</label>
                <input type="text" class="form-input" id="edit-vol-nome" required>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="edit-vol-descricao" required></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="edit-vol-descricao-curta" maxlength="200">
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="edit-vol-localizacao" required>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Tipo *</label>
                    <select class="form-select" id="edit-vol-tipo" required>
                        <option value="pontual">Pontual</option>
                        <option value="recorrente">Recorrente</option>
                        <option value="online">Online</option>
                        <option value="presencial">Presencial</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Categoria *</label>
                    <select class="form-select" id="edit-vol-categoria" required onchange="toggleEditCategoriaOutro()">
                        <option value="apoio_social">Apoio Social</option>
                        <option value="ambiente">Ambiente</option>
                        <option value="educacao">Educação</option>
                        <option value="saude">Saúde</option>
                        <option value="animais">Animais</option>
                        <option value="outro">Outro (escrever manualmente)</option>
                    </select>
                </div>
            </div>

            <div class="form-group" id="edit-categoria-outro-group" style="display: none;">
                <label class="form-label">Escreva a Categoria *</label>
                <input type="text" class="form-input" id="edit-vol-categoria-outro">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Data Início</label>
                    <input type="date" class="form-input" id="edit-vol-data-inicio">
                </div>

                <div class="form-group">
                    <label class="form-label">Data Fim</label>
                    <input type="date" class="form-input" id="edit-vol-data-fim">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Horário</label>
                <input type="text" class="form-input" id="edit-vol-horario">
            </div>

            <div class="form-group">
                <label class="form-label">Duração Estimada</label>
                <input type="text" class="form-input" id="edit-vol-duracao" placeholder="Ex: 4 horas, 1 dia, 3 meses">
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="edit-vol-organizacao" required>
            </div>

            <div class="form-group">
                <label class="form-label">Responsável</label>
                <input type="text" class="form-input" id="edit-vol-responsavel" placeholder="Nome do responsável pelo voluntariado">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto</label>
                    <input type="email" class="form-input" id="edit-vol-email">
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="edit-vol-telefone">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Website</label>
                <input type="url" class="form-input" id="edit-vol-website">
            </div>

<div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="edit-vol-imagem-url" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app</small>
</div>

            <div class="form-group">
                <label class="form-label">Requisitos</label>
                <textarea class="form-textarea" id="edit-vol-requisitos" placeholder="Requisitos necessários para participar"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Benefícios</label>
                <textarea class="form-textarea" id="edit-vol-beneficios" placeholder="Benefícios oferecidos aos voluntários"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Tarefas a Realizar</label>
                <textarea class="form-textarea" id="edit-vol-tarefas" placeholder="Descrição das tarefas que o voluntário irá realizar"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Experiência Necessária</label>
                <select class="form-select" id="edit-vol-experiencia">
                    <option value="nenhuma">Nenhuma</option>
                    <option value="basica">Básica</option>
                    <option value="intermediaria">Intermediária</option>
                    <option value="avancada">Avançada</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">Destinado a *</label>
                <select class="form-select" id="edit-vol-publico-alvo" required>
                    <option value="todos">Todos (Ajudantes e Beneficiários)</option>
                    <option value="ajudante">Apenas Ajudantes</option>
                    <option value="beneficiario">Apenas Beneficiários</option>
                </select>
                <small style="color: var(--text-gray); font-size: 12px;">Define que tipo de utilizadores podem ver este voluntariado na app</small>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="edit-vol-estado">
                    <option value="ativo">Ativo</option>
                    <option value="concluido">Concluído</option>
                    <option value="cancelado">Cancelado</option>
                    <option value="suspenso">Suspenso</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">Pontos de Voluntariado</label>
                <input type="number" class="form-input" id="edit-vol-pontos" min="0">
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-edit-voluntariado')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Guardar Alterações
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Eliminar Voluntariado -->
<div class="modal-overlay" id="modal-delete-voluntariado">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Voluntariado</h3>
            <button class="modal-close" onclick="closeModal('modal-delete-voluntariado')">✕</button>
        </div>

        <div id="delete-voluntariado-alert"></div>

        <div class="delete-warning">
            <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
            Esta ação é irreversível. O voluntariado será permanentemente eliminado.
        </div>

        <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
            <p style="margin-bottom: 8px;"><strong>Voluntariado:</strong> <span id="delete-vol-nome"></span></p>
            <p style="margin-bottom: 8px;"><strong>Organização:</strong> <span id="delete-vol-organizacao"></span></p>
            <p><strong>Localização:</strong> <span id="delete-vol-localizacao"></span></p>
        </div>

        <form id="form-delete-voluntariado" onsubmit="submitDeleteVoluntariado(event)">
            <input type="hidden" id="delete-vol-id">

            <div class="form-group">
                <label class="form-label">Para confirmar, digite "ELIMINAR":</label>
                <input type="text" class="form-input" id="delete-vol-confirm" required 
                       placeholder="Digite ELIMINAR" autocomplete="off">
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-delete-voluntariado')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-danger">
                    <i class="fas fa-trash" style="margin-right:6px;"></i>Eliminar Permanentemente
                </button>
            </div>
        </form>
    </div>
</div>

        <!-- Voluntariados Tab -->
        <div id="voluntariados-tab" class="tab-content">
            <div id="voluntariados-tab-alert"></div>
            <div class="card">
                <div class="card-header">
    <h2 class="card-title">Gestão de Voluntariados</h2>
    <div style="display: flex; gap: 10px;">
        <button class="btn btn-primary" onclick="openCreateVoluntariadoModal()">+ Novo Voluntariado</button>
    </div>
</div>
                <div class="search-bar">
    <input type="text" class="search-input" placeholder="Pesquisar voluntariados..." id="search-volunteering">
    <select class="search-input" style="flex: 0 0 200px;" id="filter-volunteering-category">
        <option value="">Todas categorias</option>
        <option value="apoio_social">Apoio Social</option>
        <option value="ambiente">Ambiente</option>
        <option value="educacao">Educação</option>
        <option value="saude">Saúde</option>
        <option value="animais">Animais</option>
    </select>
    <select class="search-input" style="flex: 0 0 200px;" id="filter-volunteering-estado">
        <option value="">Todos os estados</option>
        <option value="ativo">Ativos</option>
        <option value="concluido">Concluídos</option>
        <option value="suspenso">Suspensos</option>
    </select>
</div>
                <div id="volunteering-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar voluntariados...
                    </div>
                </div>
            </div>
        </div>

        <!-- Projetos Tab -->
        <div id="projetos-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Projetos</h2>
                    <button class="btn btn-primary" onclick="openCreateProjetoModal()">+ Novo Projeto</button>
                </div>
                <div class="search-bar">
                    <input type="text" class="search-input" placeholder="Pesquisar projetos..." id="search-projects">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-project-category">
                        <option value="">Todas categorias</option>
                        <option value="social">Social</option>
                        <option value="educacional">Educacional</option>
                        <option value="ambiental">Ambiental</option>
                        <option value="saude">Saúde</option>
                        <option value="cultural">Cultural</option>
                    </select>
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-project-estado">
                        <option value="">Todos os estados</option>
                        <option value="ativo">Ativos</option>
                        <option value="concluido">Concluídos</option>
                        <option value="suspenso">Suspensos</option>
                    </select>
                </div>
                <div id="projects-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar projetos...
                    </div>
                </div>
            </div>
        </div>

        <!-- Donativos Tab -->
        <div id="donativos-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Donativos</h2>
                    <button class="btn btn-primary" onclick="openCreateDonativoModal()">+ Novo Donativo</button>
                </div>
                <div class="search-bar">
                    <input type="text" class="search-input" placeholder="Pesquisar donativos..." id="search-donativos">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-donativo-tipo">
                        <option value="">Todos os tipos</option>
                        <option value="alimentos">Alimentos</option>
                        <option value="roupa">Roupa</option>
                        <option value="brinquedos">Brinquedos</option>
                        <option value="material">Material</option>
                        <option value="outros">Outros</option>
                    </select>
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-donativo-estado">
                        <option value="">Todos os estados</option>
                        <option value="ativo">Ativo</option>
                        <option value="suspenso">Suspenso</option>
                        <option value="finalizado">Finalizado</option>
                    </select>
                </div>
                <div id="donativos-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar donativos...
                    </div>
                </div>
            </div>
        </div>

<!-- Modal Criar Donativo -->
<div class="modal-overlay" id="modal-create-donativo">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Criar Novo Donativo</h3>
            <button class="modal-close" onclick="closeModal('modal-create-donativo')">&#10005;</button>
        </div>

        <div id="create-donativo-alert"></div>

        <form id="form-create-donativo" onsubmit="submitCreateDonativo(event)" autocomplete="off">
            <div class="form-group">
                <label class="form-label">Nome do Donativo *</label>
                <input type="text" class="form-input" id="create-don-nome" required placeholder="Ex: Recolha de Alimentos">
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="create-don-descricao" required placeholder="Descreva detalhadamente o donativo..."></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="create-don-descricao-curta" maxlength="300" placeholder="Resumo breve (max. 300 caracteres)">
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="create-don-organizacao" required placeholder="Ex: Banco Alimentar do Porto">
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="create-don-localizacao" required placeholder="Ex: Rua das Flores, Porto">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Tipo *</label>
                    <select class="form-select" id="create-don-tipo" required>
                        <option value="">Selecione o tipo</option>
                        <option value="alimentos">Alimentos</option>
                        <option value="roupa">Roupa</option>
                        <option value="brinquedos">Brinquedos</option>
                        <option value="material">Material</option>
                        <option value="outros">Outros</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Categoria</label>
                    <input type="text" class="form-input" id="create-don-categoria" placeholder="Ex: Urgente, Sazonal...">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Itens Necessários</label>
                <textarea class="form-textarea" id="create-don-itens" placeholder="Lista de itens que precisa (ex: arroz, massa, azeite...)"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Como Doar</label>
                <textarea class="form-textarea" id="create-don-como-doar" placeholder="Instrucoes de como fazer a doacao"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Horário de Receção</label>
                <input type="text" class="form-input" id="create-don-horario" placeholder="Ex: Segunda a Sexta, 9h-17h">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto *</label>
                    <input type="email" class="form-input" id="create-don-email" required placeholder="donativo@exemplo.pt">
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="create-don-telefone" placeholder="+351 912 345 678">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="create-don-estado">
                    <option value="ativo">Ativo</option>
                    <option value="suspenso">Suspenso</option>
                    <option value="finalizado">Finalizado</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">URL da Imagem</label>
                <input type="url" class="form-input" id="create-don-imagem" placeholder="https://exemplo.com/imagem.jpg">
                <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app</small>
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-create-donativo')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Criar Donativo
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Editar Donativo -->
<div class="modal-overlay" id="modal-edit-donativo">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Editar Donativo</h3>
            <button class="modal-close" onclick="closeModal('modal-edit-donativo')">&#10005;</button>
        </div>

        <div id="edit-donativo-alert"></div>

        <form id="form-edit-donativo" onsubmit="submitEditDonativo(event)" autocomplete="off">
            <input type="hidden" id="edit-don-id">

            <div class="form-group">
                <label class="form-label">Nome do Donativo *</label>
                <input type="text" class="form-input" id="edit-don-nome" required>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="edit-don-descricao" required></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="edit-don-descricao-curta" maxlength="300">
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="edit-don-organizacao" required>
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="edit-don-localizacao" required>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Tipo *</label>
                    <select class="form-select" id="edit-don-tipo" required>
                        <option value="alimentos">Alimentos</option>
                        <option value="roupa">Roupa</option>
                        <option value="brinquedos">Brinquedos</option>
                        <option value="material">Material</option>
                        <option value="outros">Outros</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Categoria</label>
                    <input type="text" class="form-input" id="edit-don-categoria">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Itens Necessários</label>
                <textarea class="form-textarea" id="edit-don-itens"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Como Doar</label>
                <textarea class="form-textarea" id="edit-don-como-doar"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Horário de Receção</label>
                <input type="text" class="form-input" id="edit-don-horario">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto *</label>
                    <input type="email" class="form-input" id="edit-don-email" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="edit-don-telefone">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">URL da Imagem</label>
                <input type="url" class="form-input" id="edit-don-imagem" placeholder="https://exemplo.com/imagem.jpg">
                <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app</small>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="edit-don-estado">
                    <option value="ativo">Ativo</option>
                    <option value="suspenso">Suspenso</option>
                    <option value="finalizado">Finalizado</option>
                </select>
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-edit-donativo')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Guardar Alterações
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Eliminar Donativo -->
<div class="modal-overlay" id="modal-delete-donativo">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Donativo</h3>
            <button class="modal-close" onclick="closeModal('modal-delete-donativo')">&#10005;</button>
        </div>

        <div id="delete-donativo-alert"></div>

        <div class="delete-warning">
            <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
            Esta ação é irreversível. O donativo será permanentemente eliminado.
        </div>

        <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
            <p style="margin-bottom: 8px;"><strong>Donativo:</strong> <span id="delete-don-nome"></span></p>
            <p><strong>Organização:</strong> <span id="delete-don-organizacao"></span></p>
        </div>

        <form id="form-delete-donativo" onsubmit="submitDeleteDonativo(event)">
            <input type="hidden" id="delete-don-id">

            <div class="form-group">
                <label class="form-label">Para confirmar, digite "ELIMINAR":</label>
                <input type="text" class="form-input" id="delete-don-confirm" required placeholder="Digite ELIMINAR" autocomplete="off">
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-delete-donativo')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-danger">
                    <i class="fas fa-trash" style="margin-right:6px;"></i>Eliminar Permanentemente
                </button>
            </div>
        </form>
    </div>
</div>

        <!-- Participações Tab -->
        <div id="participacoes-tab" class="tab-content">
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-label">Total</div>
                    <div class="stat-value" id="part-stat-total">0</div>
                    <div class="stat-change">Todas as participações</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Pendentes</div>
                    <div class="stat-value" id="part-stat-pendentes" style="color: #FF9800;">0</div>
                    <div class="stat-change">Aguardam validação</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Aprovadas</div>
                    <div class="stat-value" id="part-stat-aprovadas" style="color: #4CAF50;">0</div>
                    <div class="stat-change">Pontos atribuídos</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Rejeitadas</div>
                    <div class="stat-value" id="part-stat-rejeitadas" style="color: #F44336;">0</div>
                    <div class="stat-change">Não validadas</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Pontos Atribuídos</div>
                    <div class="stat-value" id="part-stat-pontos" style="color: var(--primary-green);">0</div>
                    <div class="stat-change">Total no sistema</div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Participações</h2>
                </div>
                
                <div class="search-bar">
                    <button class="btn" id="filter-todas" onclick="filterParticipacoes('todas')" 
                            style="background: linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%); color: white;">
                        Todas
                    </button>
                    <button class="btn btn-secondary" id="filter-pendente" onclick="filterParticipacoes('pendente')">
                        Pendentes
                    </button>
                    <button class="btn btn-secondary" id="filter-aprovada" onclick="filterParticipacoes('aprovada')">
                        Aprovadas
                    </button>
                    <button class="btn btn-secondary" id="filter-rejeitada" onclick="filterParticipacoes('rejeitada')">
                        Rejeitadas
                    </button>
                </div>
                
                <div id="participacoes-alert"></div>
                
                <div id="participacoes-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar participações...
                    </div>
                </div>
            </div>
        </div>

        <!-- Instituições Tab -->
        <div id="instituicoes-tab" class="tab-content">
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-label">Total</div>
                    <div class="stat-value" id="inst-stat-total">0</div>
                    <div class="stat-change">Todas as instituições</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Pendentes</div>
                    <div class="stat-value" id="inst-stat-pendentes" style="color: #FF9800;">0</div>
                    <div class="stat-change">Aguardam aprovação</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Aprovadas</div>
                    <div class="stat-value" id="inst-stat-aprovadas" style="color: #4CAF50;">0</div>
                    <div class="stat-change">Ativas no sistema</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Rejeitadas</div>
                    <div class="stat-value" id="inst-stat-rejeitadas" style="color: #F44336;">0</div>
                    <div class="stat-change">Não aprovadas</div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Gestão de Instituições</h2>
                </div>

                <div class="search-bar">
                    <input type="text" class="search-input" placeholder="Pesquisar instituições..." id="search-instituicoes">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-instituicao-status">
                        <option value="">Todos os status</option>
                        <option value="pendente">Pendentes</option>
                        <option value="aprovado">Aprovadas</option>
                        <option value="rejeitado">Rejeitadas</option>
                    </select>
                </div>

                <div id="instituicoes-alert"></div>

                <div id="instituicoes-table">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        A carregar instituições...
                    </div>
                </div>
            </div>
        </div>

        <!-- Sugestões Tab -->
        <div id="sugestoes-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Sugestões de Utilizadores</h2>
                </div>

                <div class="search-bar">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-sug-tipo" onchange="loadSugestoes()">
                        <option value="">Todos os tipos</option>
                        <option value="voluntariado">Voluntariado</option>
                        <option value="projeto">Projeto</option>
                        <option value="donativo">Donativo</option>
                    </select>
                </div>

                <div id="sugestoes-alert"></div>
                <div id="sugestoes-table">
                    <div class="loading"><div class="loading-spinner"></div>A carregar sugestões...</div>
                </div>
            </div>
        </div>

        <!-- Reportes Tab -->
        <div id="reportes-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Reportes de Utilizadores</h2>
                </div>

                <div class="stats-grid" id="reportes-stats">
                    <div class="stat-card">
                        <div class="stat-label">Pendentes</div>
                        <div class="stat-value" id="rep-stat-pendentes">0</div>
                        <div class="stat-change">Aguardam resolução</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-label">Resolvidos</div>
                        <div class="stat-value" id="rep-stat-resolvidos">0</div>
                        <div class="stat-change">Concluídos</div>
                    </div>
                </div>

                <div class="search-bar">
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-rep-tipo" onchange="loadReportes()">
                        <option value="">Todos os tipos</option>
                        <option value="conteudo_inapropriado">Conteúdo inapropriado</option>
                        <option value="erro">Erro</option>
                        <option value="outro">Outro</option>
                    </select>
                    <select class="search-input" style="flex: 0 0 200px;" id="filter-rep-estado" onchange="loadReportes()">
                        <option value="">Todos os estados</option>
                        <option value="pendente">Pendente</option>
                        <option value="resolvido">Resolvido</option>
                    </select>
                </div>
                <div id="reportes-alert"></div>
                <div id="reportes-table">
                    <div class="loading"><div class="loading-spinner"></div>A carregar reportes...</div>
                </div>
            </div>
        </div>

        <!-- Recompensas Tab -->
        <div id="recompensas-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Recompensas</h2>
                    <button class="btn btn-primary" onclick="abrirCriarRecompensa()">+ Nova Recompensa</button>
                </div>
                <div class="stats-grid" id="recompensas-stats">
                    <div class="stat-card"><div class="stat-label">Total</div><div class="stat-value" id="rec-stat-total">0</div></div>
                    <div class="stat-card"><div class="stat-label">Disponíveis</div><div class="stat-value" id="rec-stat-disponiveis">0</div></div>
                    <div class="stat-card"><div class="stat-label">Total Resgates</div><div class="stat-value" id="rec-stat-resgates">0</div></div>
                    <div class="stat-card"><div class="stat-label">Pontos (min/max)</div><div class="stat-value" id="rec-stat-pontos">—</div></div>
                </div>
                <div class="search-bar">
                    <input type="text" class="search-input" id="search-recompensas" placeholder="Pesquisar recompensas..." onkeyup="if(event.key==='Enter') loadRecompensas()">
                    <select class="search-input" style="flex:0 0 180px;" id="filter-rec-categoria" onchange="loadRecompensas()">
                        <option value="">Todas as categorias</option>
                        <option value="Produtos">Produtos</option>
                        <option value="Vouchers">Vouchers</option>
                        <option value="Experiências">Experiências</option>
                    </select>
                    <button class="btn btn-primary" onclick="loadRecompensas()">Pesquisar</button>
                </div>
                <div id="recompensas-alert"></div>
                <div id="recompensas-table"><div class="loading"><div class="loading-spinner"></div>A carregar recompensas...</div></div>
            </div>
        </div>

        <!-- Resgates Tab -->
        <div id="resgates-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Resgates</h2>
                </div>
                <div class="stats-grid" id="resgates-stats">
                    <div class="stat-card"><div class="stat-label">Total</div><div class="stat-value" id="res-stat-total">0</div></div>
                    <div class="stat-card"><div class="stat-label">Pendentes</div><div class="stat-value" id="res-stat-pendentes">0</div></div>
                    <div class="stat-card"><div class="stat-label">Entregues</div><div class="stat-value" id="res-stat-entregues">0</div></div>
                </div>
                <div class="search-bar">
                    <select class="search-input" style="flex:0 0 200px;" id="filter-res-estado" onchange="loadResgates()">
                        <option value="">Todos os estados</option>
                        <option value="pendente">Pendentes</option>
                        <option value="entregue">Entregues</option>
                    </select>
                </div>
                <div id="resgates-alert"></div>
                <div id="resgates-table"><div class="loading"><div class="loading-spinner"></div>A carregar resgates...</div></div>
            </div>
        </div>

    </div><!-- /.container -->

    <!-- Modal Criar/Editar Recompensa -->
    <div class="modal-overlay" id="modal-criar-recompensa">
        <div class="modal" style="max-width:540px;">
            <div class="modal-header">
                <h3 class="modal-title" id="rec-modal-title">Nova Recompensa</h3>
                <button class="modal-close" onclick="closeModal('modal-criar-recompensa')">&#10005;</button>
            </div>
            <div style="padding:20px;">
                <input type="hidden" id="rec-id">
                <div style="margin-bottom:14px;">
                    <label style="display:block;font-weight:600;margin-bottom:4px;">Nome *</label>
                    <input type="text" id="rec-nome" placeholder="Nome da recompensa" style="width:100%;padding:8px 12px;border:1px solid #ddd;border-radius:6px;font-size:14px;">
                </div>
                <div style="margin-bottom:14px;">
                    <label style="display:block;font-weight:600;margin-bottom:4px;">Descrição</label>
                    <textarea id="rec-descricao" rows="3" placeholder="Descrição da recompensa..." style="width:100%;padding:8px 12px;border:1px solid #ddd;border-radius:6px;font-size:14px;resize:vertical;"></textarea>
                </div>
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:14px;">
                    <div>
                        <label style="display:block;font-weight:600;margin-bottom:4px;">Pontos Necessários *</label>
                        <input type="number" id="rec-pontos" min="1" placeholder="ex: 100" style="width:100%;padding:8px 12px;border:1px solid #ddd;border-radius:6px;font-size:14px;">
                    </div>
                    <div>
                        <label style="display:block;font-weight:600;margin-bottom:4px;">Categoria *</label>
                        <select id="rec-categoria" style="width:100%;padding:8px 12px;border:1px solid #ddd;border-radius:6px;font-size:14px;">
                            <option value="Produtos">Produtos</option>
                            <option value="Vouchers">Vouchers</option>
                            <option value="Experiências">Experiências</option>
                        </select>
                    </div>
                </div>
                <div style="margin-bottom:14px;">
                    <label style="display:block;font-weight:600;margin-bottom:4px;">URL da Imagem</label>
                    <input type="text" id="rec-imagem" placeholder="https://..." style="width:100%;padding:8px 12px;border:1px solid #ddd;border-radius:6px;font-size:14px;">
                </div>
                <div style="margin-bottom:20px;">
                    <label style="display:flex;align-items:center;gap:8px;cursor:pointer;font-weight:600;">
                        <input type="checkbox" id="rec-disponivel" checked style="width:16px;height:16px;">
                        Disponível para resgate
                    </label>
                </div>
                <div style="display:flex;gap:12px;">
                    <button onclick="closeModal('modal-criar-recompensa')" style="flex:1;padding:10px;background:#f5f5f5;border:1px solid #ddd;border-radius:6px;cursor:pointer;font-size:14px;">Cancelar</button>
                    <button onclick="salvarRecompensa()" style="flex:2;padding:10px;background:var(--primary-green);color:#fff;border:none;border-radius:6px;cursor:pointer;font-size:14px;font-weight:600;">Guardar</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal Ver Reporte -->
    <div class="modal-overlay" id="modal-reporte">
        <div class="modal" style="max-width: 600px;">
            <div class="modal-header">
                <h3 class="modal-title">Detalhe do Reporte</h3>
                <button class="modal-close" onclick="closeModal('modal-reporte')">&#10005;</button>
            </div>
            <div id="reporte-content" style="padding: 20px; max-height: 60vh; overflow-y: auto;"></div>
        </div>
    </div>

    <!-- Modal Ver Sugestão -->
    <div class="modal-overlay" id="modal-sugestao">
        <div class="modal" style="max-width: 600px;">
            <div class="modal-header">
                <h3 class="modal-title">Detalhe da Sugestão</h3>
                <button class="modal-close" onclick="closeModal('modal-sugestao')">✕</button>
            </div>
            <div id="sugestao-content" style="padding: 20px; max-height: 60vh; overflow-y: auto;"></div>
        </div>
    </div>
    <!-- Modal Editar Utilizador -->
    <div class="modal-overlay" id="modal-edit-user">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Detalhes do Utilizador</h3>
                <button class="modal-close" onclick="closeModal('modal-edit-user')">✕</button>
            </div>

            <div id="edit-user-alert"></div>

            <div id="view-user-content">
                <div class="form-group">
                    <label class="form-label">Nome Completo</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-nome"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Email</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-email"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Tipo de Utilizador</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-tipo"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-telefone"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Morada</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-morada"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Data de Nascimento</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-data-nascimento"></div>
                </div>

                <div class="form-group">
                    <label class="form-label">Pontos</label>
                    <div class="form-input" style="background:#f5f5f5; cursor:default;" id="edit-user-pontos"></div>
                </div>

                <div class="modal-buttons">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('modal-edit-user')">
                        Fechar
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal Eliminar Utilizador -->
    <div class="modal-overlay" id="modal-delete-user">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Utilizador</h3>
                <button class="modal-close" onclick="closeModal('modal-delete-user')">✕</button>
            </div>

            <div id="delete-user-alert"></div>

            <div class="delete-warning">
                <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
                Esta ação é irreversível. Todos os dados do utilizador serão permanentemente eliminados, incluindo:
                <ul style="margin-top: 10px; margin-left: 20px;">
                    <li>Participações</li>
                    <li>Recompensas resgatadas</li>
                    <li>Histórico de pontos</li>
                </ul>
            </div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Utilizador:</strong> <span id="delete-user-nome"></span></p>
                <p style="margin-bottom: 8px;"><strong>Email:</strong> <span id="delete-user-email"></span></p>
                <p><strong>Tipo:</strong> <span id="delete-user-tipo"></span></p>
            </div>

            <form id="form-delete-user" onsubmit="submitDeleteUser(event)">
                <input type="hidden" id="delete-user-id">

                <div class="form-group">
                    <label class="form-label">Motivo da eliminação:</label>
                    <textarea class="form-input" id="delete-user-motivo" rows="3"
                              placeholder="Escreva o motivo da eliminação..." required></textarea>
                </div>

                <div class="form-group">
                    <label class="form-label">Para confirmar, digite "ELIMINAR":</label>
                    <input type="text" class="form-input" id="delete-user-confirm" required
                           placeholder="Digite ELIMINAR" autocomplete="off">
                </div>

                <div class="modal-buttons">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('modal-delete-user')">
                        Cancelar
                    </button>
                    <button type="submit" class="btn btn-danger">
                        <i class="fas fa-trash" style="margin-right:6px;"></i>Eliminar Permanentemente
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Criar Evento -->
    <div class="modal-overlay" id="modal-create-event">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Criar Novo Evento</h3>
                <button class="modal-close" onclick="closeModal('modal-create-event')">✕</button>
            </div>

            <div id="create-event-alert"></div>

            <form id="form-create-event" onsubmit="submitCreateEvent(event)">
                <div class="form-group">
                    <label class="form-label">Nome do Evento *</label>
                    <input type="text" class="form-input" id="create-event-nome" required placeholder="Ex: Festival de Música">
                </div>

                <div class="form-group">
                    <label class="form-label">Descrição</label>
                    <textarea class="form-textarea" id="create-event-descricao" placeholder="Descreva o evento..."></textarea>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                    <div class="form-group">
                        <label class="form-label">Data *</label>
                        <input type="date" class="form-input" id="create-event-data" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label">Hora *</label>
                        <input type="time" class="form-input" id="create-event-hora" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Localização *</label>
                    <input type="text" class="form-input" id="create-event-localizacao" required placeholder="Ex: Parque da Cidade, Porto">
                </div>

                <div class="form-group">
                    <label class="form-label">Tipo de Evento *</label>
                    <select class="form-select" id="create-event-tipo" required onchange="toggleCreateTipoOutro()">
                        <option value="">Selecione o tipo</option>
                        <option value="musica">Música</option>
                        <option value="cultura">Cultura</option>
                        <option value="teatro">Teatro</option>
                        <option value="workshop">Workshop</option>
                        <option value="gastronomia">Gastronomia</option>
                        <option value="desporto">Desporto</option>
                        <option value="turismo">Turismo</option>
                        <option value="festival">Festival</option>
                        <option value="outro">Outro (escrever manualmente)</option>
                    </select>
                </div>

                <div class="form-group" id="create-tipo-outro-group" style="display: none;">
                    <label class="form-label">Escreva o Tipo *</label>
                    <input type="text" class="form-input" id="create-event-tipo-outro" placeholder="Ex: Concerto, Cinema, Dança...">
                </div>

                <div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="create-event-imagem-url" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app (recomendado: 800x400px)</small>
</div>

                <div class="form-group">
                    <div class="checkbox-group" onclick="toggleCreateEventoPago()">
                        <input type="checkbox" id="create-event-pago" onchange="toggleCreateEventoPago()">
                        <label for="create-event-pago">Evento Pago</label>
                    </div>
                </div>

                <div class="form-group" id="create-preco-group" style="display: none;">
                    <label class="form-label">Preço (€) *</label>
                    <input type="number" class="form-input" id="create-event-preco" min="0" step="0.01" placeholder="0.00">
                    <small style="color: var(--text-gray); font-size: 12px;">Deixe vazio se for gratuito</small>
                </div>

                <div class="modal-buttons">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('modal-create-event')">
                        Cancelar
                    </button>
                    <button type="submit" class="btn btn-primary">
                         Criar Evento
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Editar Evento -->
    <div class="modal-overlay" id="modal-edit-event">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Editar Evento</h3>
                <button class="modal-close" onclick="closeModal('modal-edit-event')">✕</button>
            </div>

            <div id="edit-event-alert"></div>

            <form id="form-edit-event" onsubmit="submitEditEvent(event)">
                <input type="hidden" id="edit-event-id">

                <div class="form-group">
                    <label class="form-label">Nome do Evento *</label>
                    <input type="text" class="form-input" id="edit-event-nome" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Descrição</label>
                    <textarea class="form-textarea" id="edit-event-descricao"></textarea>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                    <div class="form-group">
                        <label class="form-label">Data *</label>
                        <input type="date" class="form-input" id="edit-event-data" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label">Hora *</label>
                        <input type="time" class="form-input" id="edit-event-hora" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Localização *</label>
                    <input type="text" class="form-input" id="edit-event-localizacao" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Tipo de Evento *</label>
                    <select class="form-select" id="edit-event-tipo" required onchange="toggleEditTipoOutro()">
                        <option value="musica">Música</option>
                        <option value="cultura">Cultura</option>
                        <option value="teatro">Teatro</option>
                        <option value="workshop">Workshop</option>
                        <option value="gastronomia">Gastronomia</option>
                        <option value="desporto">Desporto</option>
                        <option value="turismo">Turismo</option>
                        <option value="festival">Festival</option>
                        <option value="outro">Outro (escrever manualmente)</option>
                    </select>
                </div>

                <div class="form-group" id="edit-tipo-outro-group" style="display: none;">
                    <label class="form-label">Escreva o Tipo *</label>
                    <input type="text" class="form-input" id="edit-event-tipo-outro" placeholder="Ex: Concerto, Cinema, Dança...">
                </div>

                <div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="edit-event-imagem-url" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app</small>
</div>

                <div class="form-group">
                    <div class="checkbox-group" onclick="toggleEditEventoPago()">
                        <input type="checkbox" id="edit-event-pago" onchange="toggleEditEventoPago()">
                        <label for="edit-event-pago">Evento Pago</label>
                    </div>
                </div>

                <div class="form-group" id="edit-preco-group" style="display: none;">
                    <label class="form-label">Preço (€) *</label>
                    <input type="number" class="form-input" id="edit-event-preco" min="0" step="0.01" placeholder="0.00">
                    <small style="color: var(--text-gray); font-size: 12px;">Deixe vazio se for gratuito</small>
                </div>

                <div class="modal-buttons">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('modal-edit-event')">
                        Cancelar
                    </button>
                    <button type="submit" class="btn btn-primary">
                        Guardar Alterações
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Eliminar Evento -->
    <div class="modal-overlay" id="modal-delete-event">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Evento</h3>
                <button class="modal-close" onclick="closeModal('modal-delete-event')">✕</button>
            </div>

            <div id="delete-event-alert"></div>

            <div class="delete-warning">
                <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
                Esta ação é irreversível. O evento será permanentemente eliminado.
            </div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Evento:</strong> <span id="delete-event-nome"></span></p>
                <p style="margin-bottom: 8px;"><strong>Data:</strong> <span id="delete-event-data"></span></p>
                <p><strong>Local:</strong> <span id="delete-event-localizacao"></span></p>
            </div>

            <form id="form-delete-event" onsubmit="submitDeleteEvent(event)">
                <input type="hidden" id="delete-event-id">

                <div class="form-group">
                    <label class="form-label">Para confirmar, digite "ELIMINAR":</label>
                    <input type="text" class="form-input" id="delete-event-confirm" required 
                           placeholder="Digite ELIMINAR" autocomplete="off">
                </div>

                <div class="modal-buttons">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('modal-delete-event')">
                        Cancelar
                    </button>
                    <button type="submit" class="btn btn-danger">
                        <i class="fas fa-trash" style="margin-right:6px;"></i>Eliminar Permanentemente
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Criar Projeto -->
<div class="modal-overlay" id="modal-create-projeto">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Criar Novo Projeto</h3>
            <button class="modal-close" onclick="closeModal('modal-create-projeto')">✕</button>
        </div>

        <div id="create-projeto-alert"></div>

        <form id="form-create-projeto" onsubmit="submitCreateProjeto(event)">
            <div class="form-group">
                <label class="form-label">Nome do Projeto *</label>
                <input type="text" class="form-input" id="create-proj-nome" required placeholder="Ex: Horta Comunitária">
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="create-proj-descricao" required placeholder="Descreva detalhadamente o projeto..."></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="create-proj-descricao-curta" maxlength="200" placeholder="Resumo breve (máx. 200 caracteres)">
                <small style="color: var(--text-gray); font-size: 12px;">Aparece nas listagens</small>
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="create-proj-localizacao" required placeholder="Ex: Parque da Cidade, Porto">
            </div>

            <div class="form-group">
                <label class="form-label">Tipo *</label>
                <select class="form-select" id="create-proj-tipo" required onchange="toggleCreateProjetoTipoOutro()">
                    <option value="">Selecione o tipo</option>
                    <option value="social">Social</option>
                    <option value="ambiental">Ambiental</option>
                    <option value="educacional">Educacional</option>
                    <option value="saude">Saúde</option>
                    <option value="cultural">Cultural</option>
                    <option value="outro">Outro (escrever manualmente)</option>
                </select>
            </div>

            <div class="form-group" id="create-proj-tipo-outro-group" style="display: none;">
                <label class="form-label">Escreva o Tipo *</label>
                <input type="text" class="form-input" id="create-proj-tipo-outro" placeholder="Ex: Desportivo, Artístico...">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Data Início</label>
                    <input type="date" class="form-input" id="create-proj-data-inicio">
                </div>

                <div class="form-group">
                    <label class="form-label">Data Fim</label>
                    <input type="date" class="form-input" id="create-proj-data-fim">
                    <small style="color: var(--text-gray); font-size: 12px;">Deixe vazio se for contínuo</small>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="create-proj-organizacao" required placeholder="Ex: Junta de Freguesia do Porto">
            </div>

            <div class="form-group">
                <label class="form-label">Responsável</label>
                <input type="text" class="form-input" id="create-proj-responsavel" placeholder="Nome do responsável pelo projeto">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto</label>
                    <input type="email" class="form-input" id="create-proj-email" placeholder="projeto@exemplo.pt">
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="create-proj-telefone" placeholder="+351 912 345 678">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Website</label>
                <input type="url" class="form-input" id="create-proj-website" placeholder="https://exemplo.com">
            </div>

            <div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="create-proj-imagem" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app (recomendado: 800x400px)</small>
</div>

            <div class="form-group">
                <label class="form-label">Público Alvo</label>
                <input type="text" class="form-input" id="create-proj-publico" placeholder="A quem se destina o projeto (descrição)">
                <small style="color: var(--text-gray); font-size: 12px;">Descrição do público-alvo (ex: Famílias carenciadas)</small>
            </div>

            <div class="form-group">
                <label class="form-label">Destinado a *</label>
                <select class="form-select" id="create-proj-destinatario" required>
                    <option value="todos">Todos (Ajudantes e Beneficiários)</option>
                    <option value="ajudante">Apenas Ajudantes</option>
                    <option value="beneficiario">Apenas Beneficiários</option>
                </select>
                <small style="color: var(--text-gray); font-size: 12px;">Define que tipo de utilizadores podem ver este projeto na app</small>
            </div>

            <div class="form-group">
                <label class="form-label">Objetivos</label>
                <textarea class="form-textarea" id="create-proj-objetivos" placeholder="Objetivos do projeto"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="create-proj-estado">
                    <option value="ativo">Ativo</option>
                    <option value="concluido">Concluído</option>
                    <option value="suspenso">Suspenso</option>
                </select>
            </div>

            <div class="form-group">
    <label class="form-label">Tarefas a Realizar</label>
    <textarea class="form-textarea" id="create-proj-tarefas" placeholder="Descreva as tarefas que os participantes irão realizar"></textarea>
</div>

<div class="form-group">
    <label class="form-label">Requisitos</label>
    <textarea class="form-textarea" id="create-proj-requisitos" placeholder="Requisitos necessários para participar"></textarea>
</div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-create-projeto')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Criar Projeto
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Editar Projeto -->
<div class="modal-overlay" id="modal-edit-projeto">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title">Editar Projeto</h3>
            <button class="modal-close" onclick="closeModal('modal-edit-projeto')">✕</button>
        </div>

        <div id="edit-projeto-alert"></div>

        <form id="form-edit-projeto" onsubmit="submitEditProjeto(event)">
            <input type="hidden" id="edit-proj-id">

            <div class="form-group">
                <label class="form-label">Nome do Projeto *</label>
                <input type="text" class="form-input" id="edit-proj-nome" required>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Completa *</label>
                <textarea class="form-textarea" id="edit-proj-descricao" required></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Descrição Curta</label>
                <input type="text" class="form-input" id="edit-proj-descricao-curta" maxlength="200">
            </div>

            <div class="form-group">
                <label class="form-label">Localização *</label>
                <input type="text" class="form-input" id="edit-proj-localizacao" required>
            </div>

            <div class="form-group">
                <label class="form-label">Tipo *</label>
                <select class="form-select" id="edit-proj-tipo" required onchange="toggleEditProjetoTipoOutro()">
                    <option value="social">Social</option>
                    <option value="ambiental">Ambiental</option>
                    <option value="educacional">Educacional</option>
                    <option value="saude">Saúde</option>
                    <option value="cultural">Cultural</option>
                    <option value="outro">Outro (escrever manualmente)</option>
                </select>
            </div>

            <div class="form-group" id="edit-proj-tipo-outro-group" style="display: none;">
                <label class="form-label">Escreva o Tipo *</label>
                <input type="text" class="form-input" id="edit-proj-tipo-outro">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Data Início</label>
                    <input type="date" class="form-input" id="edit-proj-data-inicio">
                </div>

                <div class="form-group">
                    <label class="form-label">Data Fim</label>
                    <input type="date" class="form-input" id="edit-proj-data-fim">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Organização *</label>
                <input type="text" class="form-input" id="edit-proj-organizacao" required>
            </div>

            <div class="form-group">
                <label class="form-label">Responsável</label>
                <input type="text" class="form-input" id="edit-proj-responsavel">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div class="form-group">
                    <label class="form-label">Email de Contacto</label>
                    <input type="email" class="form-input" id="edit-proj-email">
                </div>

                <div class="form-group">
                    <label class="form-label">Telefone de Contacto</label>
                    <input type="tel" class="form-input" id="edit-proj-telefone">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Website</label>
                <input type="url" class="form-input" id="edit-proj-website">
            </div>

            <div class="form-group">
    <label class="form-label">URL da Imagem</label>
    <input type="url" class="form-input" id="edit-proj-imagem" placeholder="https://exemplo.com/imagem.jpg">
    <small style="color: var(--text-gray); font-size: 12px;">Link para a imagem que aparecerá na app</small>
</div>

            <div class="form-group">
                <label class="form-label">Público Alvo</label>
                <input type="text" class="form-input" id="edit-proj-publico">
                <small style="color: var(--text-gray); font-size: 12px;">Descrição do público-alvo (ex: Famílias carenciadas)</small>
            </div>

            <div class="form-group">
                <label class="form-label">Destinado a *</label>
                <select class="form-select" id="edit-proj-destinatario" required>
                    <option value="todos">Todos (Ajudantes e Beneficiários)</option>
                    <option value="ajudante">Apenas Ajudantes</option>
                    <option value="beneficiario">Apenas Beneficiários</option>
                </select>
                <small style="color: var(--text-gray); font-size: 12px;">Define que tipo de utilizadores podem ver este projeto na app</small>
            </div>

            <div class="form-group">
                <label class="form-label">Objetivos</label>
                <textarea class="form-textarea" id="edit-proj-objetivos"></textarea>
            </div>

            <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-select" id="edit-proj-estado">
                    <option value="ativo">Ativo</option>
                    <option value="concluido">Concluído</option>
                    <option value="suspenso">Suspenso</option>
                </select>
            </div>

            <div class="form-group">
    <label class="form-label">Tarefas a Realizar</label>
    <textarea class="form-textarea" id="edit-proj-tarefas"></textarea>
</div>

<div class="form-group">
    <label class="form-label">Requisitos</label>
    <textarea class="form-textarea" id="edit-proj-requisitos"></textarea>
</div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-edit-projeto')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-primary">
                    Guardar Alterações
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Eliminar Projeto -->
<div class="modal-overlay" id="modal-delete-projeto">
    <div class="modal">
        <div class="modal-header">
            <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Projeto</h3>
            <button class="modal-close" onclick="closeModal('modal-delete-projeto')">✕</button>
        </div>

        <div id="delete-projeto-alert"></div>

        <div class="delete-warning">
            <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
            Esta ação é irreversível. O projeto será permanentemente eliminado.
        </div>

        <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
            <p style="margin-bottom: 8px;"><strong>Projeto:</strong> <span id="delete-proj-nome"></span></p>
            <p style="margin-bottom: 8px;"><strong>Organização:</strong> <span id="delete-proj-organizacao"></span></p>
            <p><strong>Localização:</strong> <span id="delete-proj-localizacao"></span></p>
        </div>

        <form id="form-delete-projeto" onsubmit="submitDeleteProjeto(event)">
            <input type="hidden" id="delete-proj-id">

            <div class="form-group">
                <label class="form-label">Para confirmar, digite "ELIMINAR":</label>
                <input type="text" class="form-input" id="delete-proj-confirm" required 
                       placeholder="Digite ELIMINAR" autocomplete="off">
            </div>

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-delete-projeto')">
                    Cancelar
                </button>
                <button type="submit" class="btn btn-danger">
                    <i class="fas fa-trash" style="margin-right:6px;"></i>Eliminar Permanentemente
                </button>
            </div>
        </form>
    </div>
</div>



    <!-- Modal Detalhes Participação -->
    <div class="modal-overlay" id="modal-participacao-details">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Detalhes da Participação</h3>
                <button class="modal-close" onclick="closeModal('modal-participacao-details')">✕</button>
            </div>

            <div id="participacao-details-alert"></div>
            
            <div id="participacao-details-content">
                <!-- Conteúdo preenchido dinamicamente -->
            </div>
        </div>
    </div>

    <!-- Modal Detalhes Instituição -->
    <div class="modal-overlay" id="modal-instituicao-details">
        <div class="modal" style="max-width: 700px;">
            <div class="modal-header">
                <h3 class="modal-title">Detalhes da Instituição</h3>
                <button class="modal-close" onclick="closeModal('modal-instituicao-details')">✕</button>
            </div>

            <div id="instituicao-details-alert"></div>

            <div id="instituicao-details-content">
                <!-- Conteúdo preenchido dinamicamente -->
            </div>
        </div>
    </div>

    <!-- Modal Aprovar Instituição -->
    <div class="modal-overlay" id="modal-aprovar-instituicao">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Aprovar Instituição</h3>
                <button class="modal-close" onclick="closeModal('modal-aprovar-instituicao')">✕</button>
            </div>

            <div id="aprovar-instituicao-alert"></div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Instituição:</strong> <span id="aprovar-inst-nome"></span></p>
                <p style="margin-bottom: 8px;"><strong>Email:</strong> <span id="aprovar-inst-email"></span></p>
                <p><strong>Responsável:</strong> <span id="aprovar-inst-responsavel"></span></p>
            </div>

            <p style="color: var(--text-gray); margin-bottom: 20px;">
                Ao aprovar, a instituição poderá aceder ao painel e criar conteúdos (eventos, voluntariados, projetos, donativos).
            </p>

            <input type="hidden" id="aprovar-inst-id">

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-aprovar-instituicao')">
                    Cancelar
                </button>
                <button type="button" class="btn btn-primary" onclick="submitAprovarInstituicao()">
                    Aprovar Instituição
                </button>
            </div>
        </div>
    </div>

    <!-- Modal Rejeitar Instituição -->
    <div class="modal-overlay" id="modal-rejeitar-instituicao">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title">Rejeitar Instituição</h3>
                <button class="modal-close" onclick="closeModal('modal-rejeitar-instituicao')">✕</button>
            </div>

            <div id="rejeitar-instituicao-alert"></div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Instituição:</strong> <span id="rejeitar-inst-nome"></span></p>
                <p><strong>Email:</strong> <span id="rejeitar-inst-email"></span></p>
            </div>

            <div class="form-group">
                <label class="form-label">Motivo da Rejeição *</label>
                <textarea class="form-textarea" id="rejeitar-inst-motivo" required placeholder="Explique o motivo da rejeição..."></textarea>
            </div>

            <input type="hidden" id="rejeitar-inst-id">

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-rejeitar-instituicao')">
                    Cancelar
                </button>
                <button type="button" class="btn" style="background: var(--error); color: white;" onclick="submitRejeitarInstituicao()">
                    Rejeitar Instituição
                </button>
            </div>
        </div>
    </div>

    <!-- Modal Eliminar Instituição -->
    <div class="modal-overlay" id="modal-eliminar-instituicao">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title"><i class="fas fa-trash" style="margin-right:8px;color:#dc3545;"></i>Eliminar Instituição</h3>
                <button class="modal-close" onclick="closeModal('modal-eliminar-instituicao')">✕</button>
            </div>

            <div id="eliminar-instituicao-alert"></div>

            <div class="delete-warning">
                <strong><i class="fas fa-exclamation-triangle" style="margin-right:6px;color:#e67e22;"></i>Atenção!</strong>
                Esta ação é irreversível. Só é possível eliminar instituições que não tenham conteúdos associados.
            </div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Instituição:</strong> <span id="eliminar-inst-nome"></span></p>
                <p><strong>Email:</strong> <span id="eliminar-inst-email"></span></p>
            </div>

            <input type="hidden" id="eliminar-inst-id">

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-eliminar-instituicao')">
                    Cancelar
                </button>
                <button type="button" class="btn" style="background: var(--error); color: white;" onclick="submitEliminarInstituicao()">
                    Eliminar Instituição
                </button>
            </div>
        </div>
    </div>

    <!-- Modal Conteúdos da Instituição -->
    <div class="modal-overlay" id="modal-instituicao-conteudos">
        <div class="modal" style="max-width: 900px; max-height: 90vh; overflow-y: auto;">
            <div class="modal-header">
                <h3 class="modal-title">Conteúdos da Instituição</h3>
                <button class="modal-close" onclick="closeModal('modal-instituicao-conteudos')">✕</button>
            </div>

            <div id="instituicao-conteudos-alert"></div>

            <div style="background: var(--bg-light); padding: 12px 16px; border-radius: 8px; margin-bottom: 16px;">
                <strong id="conteudos-inst-nome"></strong>
            </div>

            <div class="search-bar" style="margin-bottom: 16px;">
                <select class="search-input" style="flex: 0 0 180px;" id="filter-inst-conteudo-tipo" onchange="filterInstituicaoConteudos()">
                    <option value="">Todos os tipos</option>
                    <option value="evento">Eventos</option>
                    <option value="voluntariado">Voluntariados</option>
                    <option value="projeto">Projetos</option>
                    <option value="donativo">Donativos</option>
                </select>
                <select class="search-input" style="flex: 0 0 180px;" id="filter-inst-conteudo-status" onchange="filterInstituicaoConteudos()">
                    <option value="">Todos os status</option>
                    <option value="pendente">Pendentes</option>
                    <option value="aprovado">Aprovados</option>
                    <option value="rejeitado">Rejeitados</option>
                </select>
            </div>

            <input type="hidden" id="conteudos-inst-id">

            <div id="instituicao-conteudos-list">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    A carregar conteúdos...
                </div>
            </div>
        </div>
    </div>

    <!-- Modal Aprovar/Rejeitar Conteúdo -->
    <div class="modal-overlay" id="modal-conteudo-acao" style="z-index: 1003;">
        <div class="modal">
            <div class="modal-header">
                <h3 class="modal-title" id="conteudo-acao-title">Ação no Conteúdo</h3>
                <button class="modal-close" onclick="closeModal('modal-conteudo-acao')">✕</button>
            </div>

            <div id="conteudo-acao-alert"></div>

            <div style="background: var(--bg-light); padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                <p style="margin-bottom: 8px;"><strong>Conteúdo:</strong> <span id="conteudo-acao-nome"></span></p>
                <p><strong>Tipo:</strong> <span id="conteudo-acao-tipo"></span></p>
            </div>

            <div class="form-group" id="conteudo-mensagem-group" style="display: none;">
                <label class="form-label">Mensagem (opcional)</label>
                <textarea class="form-textarea" id="conteudo-acao-mensagem" placeholder="Mensagem para a instituição..."></textarea>
            </div>

            <input type="hidden" id="conteudo-acao-id">
            <input type="hidden" id="conteudo-acao-tipo-conteudo">
            <input type="hidden" id="conteudo-acao-action">

            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="closeModal('modal-conteudo-acao')">
                    Cancelar
                </button>
                <button type="button" class="btn btn-primary" id="conteudo-acao-btn" onclick="submitConteudoAcao()">
                    Confirmar
                </button>
            </div>
        </div>
    </div>

    <!-- Modal Ver Detalhes do Conteúdo -->
    <div class="modal-overlay" id="modal-conteudo-detalhes" style="z-index: 1002;">
        <div class="modal" style="max-width: 700px; max-height: 85vh; overflow-y: auto;">
            <div class="modal-header">
                <h3 class="modal-title" id="conteudo-detalhes-title">Detalhes do Conteúdo</h3>
                <button class="modal-close" onclick="closeModal('modal-conteudo-detalhes')">✕</button>
            </div>
            <div id="conteudo-detalhes-body" style="padding: 0;">
                <!-- Preenchido dinamicamente -->
            </div>
            <div class="modal-buttons" id="conteudo-detalhes-actions"></div>
        </div>
    </div>

    <script>
        <?php
        $proto    = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
        $host     = $_SERVER['HTTP_HOST'];
        $adminDir = rtrim(dirname($_SERVER['REQUEST_URI']), '/');
        $baseDir  = rtrim(dirname($adminDir), '/');
        ?>
        const API_URL  = '<?= "$proto://$host$adminDir" ?>';
        const API_BASE = '<?= "$proto://$host$baseDir" ?>';
        const ADMIN_ID = <?php echo (int)$_SESSION['admin_id']; ?>;

        // Wrapper para fetch com sessão
        function authFetch(url, options = {}) {
            options.credentials = 'include';
            return fetch(url, options);
        }

        let currentUsers = [];
        let currentEvents = [];
        let currentPage = {
    users: 1,
    events: 1,
    volunteering: 1,
    projects: 1,
    participacoes: 1,
    instituicoes: 1,
    sugestoes: 1
};

let paginationData = {
    users: null,
    events: null,
    volunteering: null,
    projects: null,
    participacoes: null,
    instituicoes: null,
    sugestoes: null
};
        let currentParticipacoes = [];
        let currentParticipacoesFilter = 'todas';
        let currentParticipacao = null;
        let currentInstituicoes = [];
        let currentInstituicaoConteudos = [];

        // FUNÇÕES TOGGLE EVENTO PAGO
        function toggleCreateEventoPago() {
            const checkbox = document.getElementById('create-event-pago');
            const group = document.getElementById('create-preco-group');
            const input = document.getElementById('create-event-preco');
            
            if (checkbox.checked) {
                group.style.display = 'block';
                input.required = true;
            } else {
                group.style.display = 'none';
                input.required = false;
                input.value = '';
            }
        }

        function toggleEditEventoPago() {
            const checkbox = document.getElementById('edit-event-pago');
            const group = document.getElementById('edit-preco-group');
            const input = document.getElementById('edit-event-preco');
            
            if (checkbox.checked) {
                group.style.display = 'block';
                input.required = true;
            } else {
                group.style.display = 'none';
                input.required = false;
                input.value = '';
            }
        }

        // FUNÇÕES TOGGLE TIPO OUTRO
        function toggleCreateTipoOutro() {
            const select = document.getElementById('create-event-tipo');
            const group = document.getElementById('create-tipo-outro-group');
            const input = document.getElementById('create-event-tipo-outro');

            if (select.value === 'outro') {
                group.style.display = 'block';
                input.required = true;
            } else {
                group.style.display = 'none';
                input.required = false;
                input.value = '';
            }
        }

        function toggleCreateCategoriaOutro() {
    const select = document.getElementById('create-vol-categoria');
    const group = document.getElementById('create-categoria-outro-group');
    const input = document.getElementById('create-vol-categoria-outro');
    
    if (select.value === 'outro') {
        group.style.display = 'block';
        input.required = true;
    } else {
        group.style.display = 'none';
        input.required = false;
        input.value = '';
    }
}

        function toggleEditTipoOutro() {
            const select = document.getElementById('edit-event-tipo');
            const group = document.getElementById('edit-tipo-outro-group');
            const input = document.getElementById('edit-event-tipo-outro');
            
            if (select.value === 'outro') {
                group.style.display = 'block';
                input.required = true;
            } else {
                group.style.display = 'none';
                input.required = false;
                input.value = '';
            }
        }

        // NAVEGAÇÃO
        function showTab(tabName) {
            document.querySelectorAll('.tab').forEach(tab => tab.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(content => content.classList.remove('active'));
            
            event.target.classList.add('active');
            document.getElementById(`${tabName}-tab`).classList.add('active');
            
            if (tabName === 'dashboard') loadDashboard();
            if (tabName === 'utilizadores') loadUsers();
            if (tabName === 'eventos') loadEvents();
            if (tabName === 'voluntariados') loadVolunteering();
            if (tabName === 'projetos') loadProjects();
            if (tabName === 'donativos') loadDonativos();
            if (tabName === 'participacoes') loadParticipacoes();
            if (tabName === 'instituicoes') loadInstituicoes();
            if (tabName === 'sugestoes') loadSugestoes();
            if (tabName === 'reportes') loadReportes();
            if (tabName === 'recompensas') loadRecompensas();
            if (tabName === 'resgates') loadResgates();
            // exportar e definicoes não precisam de load
        }

        // MODAIS
        function openModal(modalId) {
            document.getElementById(modalId).classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeModal(modalId) {
            document.getElementById(modalId).classList.remove('active');
            document.body.style.overflow = 'auto';
            
            const alertElement = document.getElementById(modalId.replace('modal-', '') + '-alert');
            if (alertElement) {
                alertElement.innerHTML = '';
            }
        }

        function showModalAlert(modalId, message, type = 'error') {
            const alertElement = document.getElementById(modalId.replace('modal-', '') + '-alert');
            const alertClass = type === 'success' ? 'alert-success' : 'alert-error';
            const icon = type === 'success'
                ? '<i class="fas fa-check-circle" style="margin-right:6px;"></i>'
                : '<i class="fas fa-times-circle" style="margin-right:6px;"></i>';
            alertElement.innerHTML = `<div class="alert ${alertClass}">${icon}${message}</div>`;
        }

        function showParticipacoesAlert(message, type = 'success') {
            showTabAlert('participacoes-alert', message, type);
        }

        function showTabAlert(containerId, message, type = 'success') {
            const container = document.getElementById(containerId);
            if (!container) return;
            const alertClass = type === 'success' ? 'alert-success' : 'alert-error';
            const icon = type === 'success'
                ? '<i class="fas fa-check-circle" style="margin-right:6px;"></i>'
                : '<i class="fas fa-times-circle" style="margin-right:6px;"></i>';
            container.innerHTML = `<div class="alert ${alertClass}">${icon}${message}</div>`;
            setTimeout(() => { container.innerHTML = ''; }, 5000);
        }

        // DASHBOARD
        async function loadDashboard() {
    try {
        const response = await authFetch(`${API_URL}/admin_dashboard.php?id_admin=${ADMIN_ID}`);
        const result = await response.json();
        
        if (result.success) {
            const data = result.data;
            
            // Estatísticas gerais
            document.getElementById('total-users').textContent = data.utilizadores.total;
            document.getElementById('new-users').textContent = data.utilizadores.novos_30_dias;
            document.getElementById('active-events').textContent = data.eventos.ativos;
            document.getElementById('active-volunteering').textContent = data.voluntariados.ativos;
            document.getElementById('active-projects').textContent = data.projetos?.ativos || 0;
            document.getElementById('total-participations').textContent = data.participacoes_total;
            document.getElementById('participations-pending').textContent = data.participacoes_pendentes || 0;
            
            // Utilizadores mais ativos
            renderTopUsers(data.utilizadores.mais_ativos);
        } else {
            showError('top-users', result.message);
        }
    } catch (error) {
        console.error('Erro ao carregar dashboard:', error);
        showError('top-users', 'Erro ao conectar com o servidor');
    }
}

function renderTopUsers(users) {
    const html = users.length > 0 ? `
        <table class="table">
            <thead>
                <tr>
                    <th>Nome</th>
                    <th>Tipo</th>
                    <th>Pontos</th>
                    <th>Participações</th>
                </tr>
            </thead>
            <tbody>
                ${users.map(user => `
                    <tr>
                        <td><strong>${user.nome}</strong></td>
                        <td><span class="badge badge-info">${user.tipo}</span></td>
                        <td><strong style="color: var(--primary-green);">${user.pontos}</strong></td>
                        <td>${user.total_participacoes}</td>
                    </tr>
                `).join('')}
            </tbody>
        </table>
    ` : '<p class="empty-message">Sem utilizadores ativos ainda. Os utilizadores com mais pontos aparecerão aqui.</p>';
    
    document.getElementById('top-users').innerHTML = html;
}

        // UTILIZADORES
        async function loadUsers(page = 1) {
            try {
                const tipo = document.getElementById('filter-user-type').value;
                const search = document.getElementById('search-users').value;
                
                let url = `${API_URL}/admin_usuarios.php?id_admin=${ADMIN_ID}&page=${page}`;
                if (tipo) url += `&tipo=${tipo}`;
                if (search) url += `&search=${encodeURIComponent(search)}`;
                
                const response = await authFetch(url);
                const result = await response.json();
                
                if (result.success) {
    currentUsers = result.data.utilizadores;
    paginationData.users = result.data.pagination;
    renderUsersTable(currentUsers, result.data.pagination);
                } else {
                    showError('users-table', result.message);
                }
            } catch (error) {
                console.error('Erro ao carregar utilizadores:', error);
                showError('users-table', 'Erro ao conectar com o servidor');
            }
        }

        function renderUsersTable(users, pagination) {
            let html = users.length > 0 ? `
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nome</th>
                            <th>Email</th>
                            <th>Tipo</th>
                            <th>Pontos</th>
                            <th>Data Criação</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${users.map(user => `
                            <tr>
                                <td>${user.id}</td>
                                <td><strong>${user.nome}</strong></td>
                                <td>${user.email}</td>
                                <td><span class="badge badge-info">${user.tipo}</span></td>
                                <td><strong style="color: var(--primary-green);">${user.pontos}</strong></td>
                                <td>${new Date(user.data_criacao).toLocaleDateString('pt-PT')}</td>
                                <td>
                                    <div class="action-buttons">
                                        <button class="btn-icon btn-view" onclick="viewUser(${user.id})" title="Ver detalhes"><i class="fas fa-eye"></i></button>
                                        <button class="btn-icon btn-delete" onclick="deleteUser(${user.id})" title="Eliminar"><i class="fas fa-trash"></i></button>
                                    </div>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            ` : '<p class="empty-message">Nenhum utilizador encontrado</p>';
            
            html += renderPagination(pagination, 'users');
            document.getElementById('users-table').innerHTML = html;
        }

        function viewUser(userId) {
            const user = currentUsers.find(u => u.id === userId);

            if (!user) {
                alert('Utilizador não encontrado');
                return;
            }

            document.getElementById('edit-user-nome').textContent = user.nome || '—';
            document.getElementById('edit-user-email').textContent = user.email || '—';
            document.getElementById('edit-user-tipo').textContent = user.tipo || '—';
            document.getElementById('edit-user-telefone').textContent = user.telefone || '—';
            document.getElementById('edit-user-morada').textContent = user.morada || '—';
            document.getElementById('edit-user-data-nascimento').textContent = user.data_nascimento || '—';
            document.getElementById('edit-user-pontos').textContent = user.pontos ?? '0';

            openModal('modal-edit-user');
        }

        function deleteUser(userId) {
            const user = currentUsers.find(u => u.id === userId);
            
            if (!user) {
                alert('Utilizador não encontrado');
                return;
            }

            document.getElementById('delete-user-id').value = user.id;
            document.getElementById('delete-user-nome').textContent = user.nome;
            document.getElementById('delete-user-email').textContent = user.email;
            document.getElementById('delete-user-tipo').textContent = user.tipo;
            document.getElementById('delete-user-motivo').value = '';
            document.getElementById('delete-user-confirm').value = '';

            openModal('modal-delete-user');
        }

        async function submitDeleteUser(event) {
            event.preventDefault();

            const confirmText = document.getElementById('delete-user-confirm').value;
            
            if (confirmText !== 'ELIMINAR') {
                showModalAlert('modal-delete-user', 'Por favor, digite "ELIMINAR" para confirmar', 'error');
                return;
            }

            const userId = document.getElementById('delete-user-id').value;
            const motivo = document.getElementById('delete-user-motivo').value.trim();
            const data = {
                id_admin: ADMIN_ID,
                id_utilizador: parseInt(userId),
                motivo: motivo
            };

            try {
                const response = await authFetch(`${API_URL}/admin_usuarios.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });

                const result = await response.json();

                if (result.success) {
                    showModalAlert('modal-delete-user', 'Utilizador eliminado com sucesso!', 'success');
                    setTimeout(() => {
                        closeModal('modal-delete-user');
                        loadUsers();
                    }, 1500);
                } else {
                    showModalAlert('modal-delete-user', result.message, 'error');
                }
            } catch (error) {
                console.error('Erro ao eliminar utilizador:', error);
                showModalAlert('modal-delete-user', 'Erro ao conectar com o servidor', 'error');
            }
        }

        // EVENTOS
        async function loadEvents(page = 1) {
            try {
                const status = document.getElementById('filter-event-status').value;
                const categoria = document.getElementById('filter-event-category').value;
                const search = document.getElementById('search-events').value;

                let url = `${API_URL}/admin_eventos.php?id_admin=${ADMIN_ID}&page=${page}`;
                if (status) url += `&status=${status}`;
                if (categoria) url += `&tipo=${encodeURIComponent(categoria)}`;
                if (search) url += `&search=${encodeURIComponent(search)}`;
                
                const response = await authFetch(url);
                const result = await response.json();
                
                if (result.success) {
                    currentEvents = result.data.eventos;
                    renderEventsTable(currentEvents, result.data.pagination);
                    if (result.data.categorias) updateFilterOptions('filter-event-category', result.data.categorias, 'Todas categorias');
                } else {
                    showError('events-table', result.message);
                }
            } catch (error) {
                console.error('Erro ao carregar eventos:', error);
                showError('events-table', 'Erro ao conectar com o servidor');
            }
        }

        function renderEventsTable(events, pagination) {
            const hoje = new Date();
            hoje.setHours(0,0,0,0);

            let html = events.length > 0 ? `
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nome</th>
                            <th>Data</th>
                            <th>Hora</th>
                            <th>Local</th>
                            <th>Tipo</th>
                            <th>Origem</th>
                            <th>Estado</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${events.map(event => {
                            const dataEvento = new Date(event.data);
                            const ePassado = dataEvento < hoje;
                            return `
                            <tr>
                                <td>${event.id}</td>
                                <td><strong>${event.nome}</strong></td>
                                <td>${new Date(event.data + 'T00:00:00').toLocaleDateString('pt-PT')}</td>
                                <td>${event.hora || 'N/A'}</td>
                                <td>${event.localizacao}</td>
                                <td><span class="badge badge-info">${event.tipo}</span></td>
                                <td>${event.instituicao_nome
                                    ? '<span class="badge" style="background: #E3F2FD; color: #1565C0;">' + event.instituicao_nome + '</span>'
                                    : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Admin</span>'}</td>
                                <td><span class="badge" style="background: ${ePassado ? '#FFF3E0' : '#E8F5E9'}; color: ${ePassado ? '#EF6C00' : '#2E7D32'};">${ePassado ? 'concluído' : 'ativo'}</span></td>
                                <td>
                                    <div class="action-buttons">
                                        ${!event.instituicao_nome ? `<button class="btn-icon btn-edit" onclick="editEvent(${event.id})" title="Editar"><i class="fas fa-edit"></i></button>` : ''}
                                        <button class="btn-icon btn-delete" onclick="deleteEvent(${event.id})" title="Eliminar"><i class="fas fa-trash"></i></button>
                                    </div>
                                </td>
                            </tr>`;
                        }).join('')}
                    </tbody>
                </table>
            ` : '<p class="empty-message">Nenhum evento encontrado</p>';
            
            html += renderPagination(pagination, 'events');
            document.getElementById('events-table').innerHTML = html;
        }

        // CRIAR EVENTO
        function openCreateEventModal() {
            document.getElementById('form-create-event').reset();
            document.getElementById('create-tipo-outro-group').style.display = 'none';
            document.getElementById('create-preco-group').style.display = 'none';
            
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('create-event-data').min = today;
            
            openModal('modal-create-event');
        }

        async function submitCreateEvent(event) {
            event.preventDefault();

            const tipoSelect = document.getElementById('create-event-tipo').value;
            const tipoOutro = document.getElementById('create-event-tipo-outro').value;
            const tipoFinal = tipoSelect === 'outro' ? tipoOutro.toLowerCase() : tipoSelect;
            
            const eventoPago = document.getElementById('create-event-pago').checked;
            const preco = eventoPago ? parseFloat(document.getElementById('create-event-preco').value) : null;
            
            const data = {
                id_admin: ADMIN_ID,
                nome: document.getElementById('create-event-nome').value,
                descricao: document.getElementById('create-event-descricao').value,
                data: document.getElementById('create-event-data').value,
                hora: document.getElementById('create-event-hora').value,
                localizacao: document.getElementById('create-event-localizacao').value,
                tipo: tipoFinal,
                evento_pago: eventoPago ? 1 : 0,
                preco: preco,
                imagem_url: document.getElementById('create-event-imagem-url').value || null
            };

            try {
                const response = await authFetch(`${API_URL}/admin_eventos.php`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });

                const result = await response.json();

                if (result.success) {
                    showModalAlert('modal-create-event', 'Evento criado com sucesso!', 'success');
                    setTimeout(() => {
                        closeModal('modal-create-event');
                        loadEvents();
                    }, 1500);
                } else {
                    showModalAlert('modal-create-event', result.message, 'error');
                }
            } catch (error) {
                console.error('Erro ao criar evento:', error);
                showModalAlert('modal-create-event', 'Erro ao conectar com o servidor', 'error');
            }
        }

        // EDITAR EVENTO
        function editEvent(eventId) {
            const event = currentEvents.find(e => e.id === eventId);
            
            if (!event) {
                alert('Evento não encontrado');
                return;
            }

            document.getElementById('edit-event-id').value = event.id;
            document.getElementById('edit-event-nome').value = event.nome;
            document.getElementById('edit-event-descricao').value = event.descricao || '';
            document.getElementById('edit-event-data').value = event.data;
            document.getElementById('edit-event-hora').value = event.hora || '';
            document.getElementById('edit-event-localizacao').value = event.localizacao;
            document.getElementById('edit-event-imagem-url').value = event.imagem_url || '';
            
            const eventoPago = event.evento_pago == 1;
            document.getElementById('edit-event-pago').checked = eventoPago;
            if (eventoPago) {
                document.getElementById('edit-preco-group').style.display = 'block';
                document.getElementById('edit-event-preco').value = event.preco || '';
                document.getElementById('edit-event-preco').required = true;
            } else {
                document.getElementById('edit-preco-group').style.display = 'none';
                document.getElementById('edit-event-preco').value = '';
                document.getElementById('edit-event-preco').required = false;
            }
            
            const tiposPreDefinidos = ['musica', 'cultura', 'teatro', 'workshop', 'gastronomia', 'desporto', 'turismo', 'festival'];
            
            if (tiposPreDefinidos.includes(event.tipo)) {
                document.getElementById('edit-event-tipo').value = event.tipo;
            } else {
                document.getElementById('edit-event-tipo').value = 'outro';
                document.getElementById('edit-event-tipo-outro').value = event.tipo;
                toggleEditTipoOutro();
            }

            openModal('modal-edit-event');
        }

        async function submitEditEvent(event) {
            event.preventDefault();

            const eventId = document.getElementById('edit-event-id').value;
            const tipoSelect = document.getElementById('edit-event-tipo').value;
            const tipoOutro = document.getElementById('edit-event-tipo-outro').value;
            const tipoFinal = tipoSelect === 'outro' ? tipoOutro.toLowerCase() : tipoSelect;
            
            const eventoPago = document.getElementById('edit-event-pago').checked;
            const preco = eventoPago ? parseFloat(document.getElementById('edit-event-preco').value) : null;
            
            const data = {
                id_admin: ADMIN_ID,
                id_evento: parseInt(eventId),
                nome: document.getElementById('edit-event-nome').value,
                descricao: document.getElementById('edit-event-descricao').value,
                data: document.getElementById('edit-event-data').value,
                hora: document.getElementById('edit-event-hora').value,
                localizacao: document.getElementById('edit-event-localizacao').value,
                tipo: tipoFinal,
                evento_pago: eventoPago ? 1 : 0,
                preco: preco,
                imagem_url: document.getElementById('edit-event-imagem-url').value || null
            };

            try {
                const response = await authFetch(`${API_URL}/admin_eventos.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });

                const result = await response.json();

                if (result.success) {
                    showModalAlert('modal-edit-event', 'Evento atualizado com sucesso!', 'success');
                    setTimeout(() => {
                        closeModal('modal-edit-event');
                        loadEvents();
                    }, 1500);
                } else {
                    showModalAlert('modal-edit-event', result.message, 'error');
                }
            } catch (error) {
                console.error('Erro ao editar evento:', error);
                showModalAlert('modal-edit-event', 'Erro ao conectar com o servidor', 'error');
            }
        }

        // ELIMINAR EVENTO
        function deleteEvent(eventId) {
            const event = currentEvents.find(e => e.id === eventId);
            
            if (!event) {
                alert('Evento não encontrado');
                return;
            }

            document.getElementById('delete-event-id').value = event.id;
            document.getElementById('delete-event-nome').textContent = event.nome;
            document.getElementById('delete-event-data').textContent = new Date(event.data + 'T00:00:00').toLocaleDateString('pt-PT');
            document.getElementById('delete-event-localizacao').textContent = event.localizacao;
            document.getElementById('delete-event-confirm').value = '';

            openModal('modal-delete-event');
        }

        async function submitDeleteEvent(event) {
            event.preventDefault();

            const confirmText = document.getElementById('delete-event-confirm').value;
            
            if (confirmText !== 'ELIMINAR') {
                showModalAlert('modal-delete-event', 'Por favor, digite "ELIMINAR" para confirmar', 'error');
                return;
            }

            const eventId = document.getElementById('delete-event-id').value;
            const data = {
                id_admin: ADMIN_ID,
                id_evento: parseInt(eventId)
            };

            try {
                const response = await authFetch(`${API_URL}/admin_eventos.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });

                const result = await response.json();

                if (result.success) {
                    showModalAlert('modal-delete-event', 'Evento eliminado com sucesso!', 'success');
                    setTimeout(() => {
                        closeModal('modal-delete-event');
                        loadEvents();
                    }, 1500);
                } else {
                    showModalAlert('modal-delete-event', result.message, 'error');
                }
            } catch (error) {
                console.error('Erro ao eliminar evento:', error);
                showModalAlert('modal-delete-event', 'Erro ao conectar com o servidor', 'error');
            }
        }

        // VOLUNTARIADOS
        async function loadVolunteering(page = 1) {
    try {
        const categoria = document.getElementById('filter-volunteering-category').value;
        const estado = document.getElementById('filter-volunteering-estado')?.value || '';
        const search = document.getElementById('search-volunteering').value;

        let url = `${API_URL}/admin_voluntariados.php?id_admin=${ADMIN_ID}&page=${page}`;
        if (categoria) url += `&categoria=${categoria}`;
        if (estado) url += `&estado=${estado}`;
        if (search) url += `&search=${encodeURIComponent(search)}`;
        
        console.log('URL:', url);
        
        const response = await authFetch(url);
        
        if (!response.ok) {
            throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }
        
        // Pegar o texto RAW
        let text = await response.text();
        
        console.log('Response LENGTH:', text.length);
        console.log('Primeiros 200 chars:', text.substring(0, 200));
        console.log('Últimos 200 chars:', text.substring(Math.max(0, text.length - 200)));
        
        // LIMPAR: Remover BOM e espaços/quebras de linha antes e depois
        text = text.replace(/^\uFEFF/, '');  // Remove BOM
        text = text.trim();  // Remove espaços/quebras antes e depois
        
        // Verificar se começa com { e termina com }
        if (!text.startsWith('{')) {
            console.error('Texto NÃO começa com {');
            console.error('Texto completo:', text);
            throw new Error('Resposta inválida: não é JSON válido');
        }
        
        if (!text.endsWith('}')) {
            console.error('Texto NÃO termina com }');
            console.error('Texto completo:', text);
            throw new Error('Resposta inválida: JSON incompleto');
        }
        
        // Fazer parse
        let result;
        try {
            result = JSON.parse(text);
        } catch (parseError) {
            console.error('ERRO NO PARSE:', parseError);
            console.error('Texto na posição do erro:', text.substring(Math.max(0, 100), 120));
            throw parseError;
        }
        
        console.log('Parse OK! Voluntariados:', result.data?.voluntariados?.length || 0);
        
        if (result.success) {
            currentVoluntariados = result.data.voluntariados;
            renderVolunteeringTable(currentVoluntariados, result.data.pagination);
            if (result.data.categorias) updateFilterOptions('filter-volunteering-category', result.data.categorias, 'Todas categorias');
        } else {
            showError('volunteering-table', result.message);
        }
    } catch (error) {
        console.error('Erro completo:', error);
        console.error('Stack:', error.stack);
        showError('volunteering-table', 'Erro ao conectar com o servidor: ' + error.message);
    }
}

        // CRIAR VOLUNTARIADO
function openCreateVoluntariadoModal() {
    document.getElementById('form-create-voluntariado').reset();
    
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('create-vol-data-inicio').min = today;
    
    openModal('modal-create-voluntariado');
}

async function submitCreateVoluntariado(event) {
    event.preventDefault();

    const data = {
        id_admin: ADMIN_ID,
        nome: document.getElementById('create-vol-nome').value,
        descricao: document.getElementById('create-vol-descricao').value,
        descricao_curta: document.getElementById('create-vol-descricao-curta').value || null,
        localizacao: document.getElementById('create-vol-localizacao').value,
        tipo: document.getElementById('create-vol-tipo').value,
        categoria: (() => {
    const categoriaSelect = document.getElementById('create-vol-categoria').value;
    const categoriaOutro = document.getElementById('create-vol-categoria-outro').value;
    return categoriaSelect === 'outro' ? categoriaOutro.toLowerCase() : categoriaSelect;
})(),
        data_inicio: document.getElementById('create-vol-data-inicio').value || null,
        data_fim: document.getElementById('create-vol-data-fim').value || null,
        horario: document.getElementById('create-vol-horario').value || null,
        duracao_estimada: document.getElementById('create-vol-duracao').value || null,
        organizacao: document.getElementById('create-vol-organizacao').value,
        responsavel: document.getElementById('create-vol-responsavel').value || null,
        contacto_email: document.getElementById('create-vol-email').value || null,
        contacto_telefone: document.getElementById('create-vol-telefone').value || null,
        website: document.getElementById('create-vol-website').value || null,
        imagem_url: document.getElementById('create-vol-imagem-url').value || null,
        requisitos: document.getElementById('create-vol-requisitos').value || null,
        beneficios: document.getElementById('create-vol-beneficios').value || null,
        tarefas: document.getElementById('create-vol-tarefas').value || null,
        experiencia_necessaria: document.getElementById('create-vol-experiencia').value || 'nenhuma',
        pontos_voluntariado: parseInt(document.getElementById('create-vol-pontos').value) || 20,
        publico_alvo: document.getElementById('create-vol-publico-alvo').value,
        estado: document.getElementById('create-vol-estado').value,
        vagas_totais: 999,
        vagas_disponiveis: 999
    };

    try {
        const response = await authFetch(`${API_URL}/admin_voluntariados.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-create-voluntariado', 'Voluntariado criado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-create-voluntariado');
                loadVolunteering();
            }, 1500);
        } else {
            showModalAlert('modal-create-voluntariado', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao criar voluntariado:', error);
        showModalAlert('modal-create-voluntariado', 'Erro ao conectar com o servidor', 'error');
    }
}

        function renderVolunteeringTable(volunteering, pagination) {
    let html = volunteering.length > 0 ? `
        <table class="table">
            <thead>
    <tr>
        <th>ID</th>
        <th>Nome</th>
        <th>Organização</th>
        <th>Categoria</th>
        <th>Localização</th>
        <th>Datas</th>
        <th>Origem</th>
        <th>Estado</th>
        <th>Ações</th>
    </tr>
</thead>
            <tbody>
                ${volunteering.map(vol => `
                    <tr>
                        <td>${vol.id}</td>
                        <td><strong>${vol.nome}</strong></td>
                        <td>${vol.organizacao || 'N/A'}</td>
                        <td><span class="badge badge-info">${vol.categoria || 'N/A'}</span></td>
                        <td>${vol.localizacao || 'N/A'}</td>
                        <td>
                            ${vol.data_inicio ? new Date(vol.data_inicio).toLocaleDateString('pt-PT') : 'N/A'}
                            ${vol.data_fim ? ' - ' + new Date(vol.data_fim).toLocaleDateString('pt-PT') : ''}
                        </td>
                        <td>${vol.instituicao_nome
                            ? '<span class="badge" style="background: #E3F2FD; color: #1565C0;">' + vol.instituicao_nome + '</span>'
                            : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Admin</span>'}</td>
                        <td><span class="badge badge-${vol.estado === 'ativo' ? 'success' : vol.estado === 'concluido' ? 'info' : 'warning'}">${vol.estado || 'ativo'}</span></td>
                        <td>
    <div class="action-buttons">
        ${!vol.instituicao_nome ? `<button class="btn-icon btn-edit" onclick="editVoluntariado(${vol.id})" title="Editar"><i class="fas fa-edit"></i></button>` : ''}
        <button class="btn-icon btn-delete" onclick="deleteVoluntariado(${vol.id})" title="Eliminar"><i class="fas fa-trash"></i></button>
    </div>
</td>
                    </tr>
                `).join('')}
            </tbody>
        </table>
    ` : '<p class="empty-message">Nenhum voluntariado encontrado</p>';
    
    html += renderPagination(pagination, 'volunteering');
    document.getElementById('volunteering-table').innerHTML = html;
}

// EDITAR VOLUNTARIADO
let currentVoluntariados = [];

function toggleEditCategoriaOutro() {
    const select = document.getElementById('edit-vol-categoria');
    const group = document.getElementById('edit-categoria-outro-group');
    const input = document.getElementById('edit-vol-categoria-outro');
    
    if (select.value === 'outro') {
        group.style.display = 'block';
        input.required = true;
    } else {
        group.style.display = 'none';
        input.required = false;
        input.value = '';
    }
}

function editVoluntariado(volId) {
    const vol = currentVoluntariados.find(v => v.id === volId);
    
    if (!vol) {
        alert('Voluntariado não encontrado');
        return;
    }

    document.getElementById('edit-vol-id').value = vol.id;
    document.getElementById('edit-vol-nome').value = vol.nome;
    document.getElementById('edit-vol-descricao').value = vol.descricao;
    document.getElementById('edit-vol-descricao-curta').value = vol.descricao_curta || '';
    document.getElementById('edit-vol-localizacao').value = vol.localizacao;
    document.getElementById('edit-vol-tipo').value = vol.tipo;
    document.getElementById('edit-vol-data-inicio').value = vol.data_inicio || '';
    document.getElementById('edit-vol-data-fim').value = vol.data_fim || '';
    document.getElementById('edit-vol-horario').value = vol.horario || '';
    document.getElementById('edit-vol-duracao').value = vol.duracao_estimada || '';
    document.getElementById('edit-vol-organizacao').value = vol.organizacao;
    document.getElementById('edit-vol-responsavel').value = vol.responsavel || '';
    document.getElementById('edit-vol-email').value = vol.contacto_email || '';
    document.getElementById('edit-vol-telefone').value = vol.contacto_telefone || '';
    document.getElementById('edit-vol-website').value = vol.website || '';
    document.getElementById('edit-vol-imagem-url').value = vol.imagem_url || '';
    document.getElementById('edit-vol-requisitos').value = vol.requisitos || '';
    document.getElementById('edit-vol-beneficios').value = vol.beneficios || '';
    document.getElementById('edit-vol-tarefas').value = vol.tarefas || '';
    document.getElementById('edit-vol-experiencia').value = vol.experiencia_necessaria || 'nenhuma';
    document.getElementById('edit-vol-pontos').value = vol.pontos_voluntariado || 20;
    document.getElementById('edit-vol-publico-alvo').value = vol.publico_alvo || 'todos';
    document.getElementById('edit-vol-estado').value = vol.estado || 'ativo';

    const categoriasPreDefinidas = ['apoio_social', 'ambiente', 'educacao', 'saude', 'animais'];
    
    if (categoriasPreDefinidas.includes(vol.categoria)) {
        document.getElementById('edit-vol-categoria').value = vol.categoria;
    } else {
        document.getElementById('edit-vol-categoria').value = 'outro';
        document.getElementById('edit-vol-categoria-outro').value = vol.categoria;
        toggleEditCategoriaOutro();
    }

    openModal('modal-edit-voluntariado');
}

async function submitEditVoluntariado(event) {
    event.preventDefault();

    const volId = document.getElementById('edit-vol-id').value;
    const categoriaSelect = document.getElementById('edit-vol-categoria').value;
    const categoriaOutro = document.getElementById('edit-vol-categoria-outro').value;
    const categoriaFinal = categoriaSelect === 'outro' ? categoriaOutro.toLowerCase() : categoriaSelect;
    
    const data = {
        id_admin: ADMIN_ID,
        id_voluntariado: parseInt(volId),
        nome: document.getElementById('edit-vol-nome').value,
        descricao: document.getElementById('edit-vol-descricao').value,
        descricao_curta: document.getElementById('edit-vol-descricao-curta').value || null,
        localizacao: document.getElementById('edit-vol-localizacao').value,
        tipo: document.getElementById('edit-vol-tipo').value,
        categoria: categoriaFinal,
        data_inicio: document.getElementById('edit-vol-data-inicio').value || null,
        data_fim: document.getElementById('edit-vol-data-fim').value || null,
        horario: document.getElementById('edit-vol-horario').value || null,
        duracao_estimada: document.getElementById('edit-vol-duracao').value || null,
        organizacao: document.getElementById('edit-vol-organizacao').value,
        responsavel: document.getElementById('edit-vol-responsavel').value || null,
        contacto_email: document.getElementById('edit-vol-email').value || null,
        contacto_telefone: document.getElementById('edit-vol-telefone').value || null,
        website: document.getElementById('edit-vol-website').value || null,
        imagem_url: document.getElementById('edit-vol-imagem-url').value || null,
        requisitos: document.getElementById('edit-vol-requisitos').value || null,
        beneficios: document.getElementById('edit-vol-beneficios').value || null,
        tarefas: document.getElementById('edit-vol-tarefas').value || null,
        experiencia_necessaria: document.getElementById('edit-vol-experiencia').value || 'nenhuma',
        pontos_voluntariado: parseInt(document.getElementById('edit-vol-pontos').value) || 20,
        publico_alvo: document.getElementById('edit-vol-publico-alvo').value,
        estado: document.getElementById('edit-vol-estado').value
    };

    try {
        const response = await authFetch(`${API_URL}/admin_voluntariados.php`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-edit-voluntariado', 'Voluntariado atualizado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-edit-voluntariado');
                loadVolunteering();
            }, 1500);
        } else {
            showModalAlert('modal-edit-voluntariado', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao editar voluntariado:', error);
        showModalAlert('modal-edit-voluntariado', 'Erro ao conectar com o servidor', 'error');
    }
}

// ELIMINAR VOLUNTARIADO
function deleteVoluntariado(volId) {
    const vol = currentVoluntariados.find(v => v.id === volId);
    
    if (!vol) {
        alert('Voluntariado não encontrado');
        return;
    }

    document.getElementById('delete-vol-id').value = vol.id;
    document.getElementById('delete-vol-nome').textContent = vol.nome;
    document.getElementById('delete-vol-organizacao').textContent = vol.organizacao;
    document.getElementById('delete-vol-localizacao').textContent = vol.localizacao;
    document.getElementById('delete-vol-confirm').value = '';

    openModal('modal-delete-voluntariado');
}

async function submitDeleteVoluntariado(event) {
    event.preventDefault();

    const confirmText = document.getElementById('delete-vol-confirm').value;
    
    if (confirmText !== 'ELIMINAR') {
        showModalAlert('modal-delete-voluntariado', 'Por favor, digite "ELIMINAR" para confirmar', 'error');
        return;
    }

    const volId = document.getElementById('delete-vol-id').value;
    const data = {
        id_admin: ADMIN_ID,
        id_voluntariado: parseInt(volId)
    };

    try {
        const response = await authFetch(`${API_URL}/admin_voluntariados.php`, {
            method: 'DELETE',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-delete-voluntariado', 'Voluntariado eliminado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-delete-voluntariado');
                loadVolunteering();
            }, 1500);
        } else {
            showModalAlert('modal-delete-voluntariado', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao eliminar voluntariado:', error);
        showModalAlert('modal-delete-voluntariado', 'Erro ao conectar com o servidor', 'error');
    }
}

        // PROJETOS
let currentProjetos = [];

async function loadProjects(page = 1) {
    try {
        const search = document.getElementById('search-projects').value;
        const categoria = document.getElementById('filter-project-category').value;
        const estado = document.getElementById('filter-project-estado').value;

        let url = `${API_URL}/admin_projetos.php?id_admin=${ADMIN_ID}&page=${page}`;
        if (search) url += `&search=${encodeURIComponent(search)}`;
        if (categoria) url += `&tipo=${encodeURIComponent(categoria)}`;
        if (estado) url += `&estado=${encodeURIComponent(estado)}`;

        const response = await authFetch(url);
        const result = await response.json();

        if (result.success) {
            currentProjetos = result.data.projetos;
            renderProjectsTable(currentProjetos, result.data.pagination);
            if (result.data.categorias) updateFilterOptions('filter-project-category', result.data.categorias, 'Todas categorias');
        } else {
            showError('projects-table', result.message);
        }
    } catch (error) {
        console.error('Erro ao carregar projetos:', error);
        showError('projects-table', 'Erro ao conectar com o servidor');
    }
}

// CRIAR PROJETO
function toggleCreateProjetoTipoOutro() {
    const select = document.getElementById('create-proj-tipo');
    const group = document.getElementById('create-proj-tipo-outro-group');
    const input = document.getElementById('create-proj-tipo-outro');
    
    if (select.value === 'outro') {
        group.style.display = 'block';
        input.required = true;
    } else {
        group.style.display = 'none';
        input.required = false;
        input.value = '';
    }
}

function openCreateProjetoModal() {
    document.getElementById('form-create-projeto').reset();
    document.getElementById('create-proj-tipo-outro-group').style.display = 'none';
    
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('create-proj-data-inicio').min = today;
    
    openModal('modal-create-projeto');
}

async function submitCreateProjeto(event) {
    event.preventDefault();

    const tipoSelect = document.getElementById('create-proj-tipo').value;
    const tipoOutro = document.getElementById('create-proj-tipo-outro').value;
    const tipoFinal = tipoSelect === 'outro' ? tipoOutro.toLowerCase() : tipoSelect;
    
    const data = {
        id_admin: ADMIN_ID,
        nome: document.getElementById('create-proj-nome').value,
        descricao: document.getElementById('create-proj-descricao').value,
        descricao_curta: document.getElementById('create-proj-descricao-curta').value || null,
        localizacao: document.getElementById('create-proj-localizacao').value,
        tipo: tipoFinal,
        data_inicio: document.getElementById('create-proj-data-inicio').value || null,
        data_fim: document.getElementById('create-proj-data-fim').value || null,
        organizacao: document.getElementById('create-proj-organizacao').value,
        responsavel: document.getElementById('create-proj-responsavel').value || null,
        contacto_email: document.getElementById('create-proj-email').value || null,
        contacto_telefone: document.getElementById('create-proj-telefone').value || null,
        website: document.getElementById('create-proj-website').value || null,
        imagem_url: document.getElementById('create-proj-imagem').value || null,
        publico_alvo: document.getElementById('create-proj-publico').value || null,
        destinatario: document.getElementById('create-proj-destinatario').value,
        objetivos: document.getElementById('create-proj-objetivos').value || null,
        tarefas: document.getElementById('create-proj-tarefas').value || null,
        requisitos: document.getElementById('create-proj-requisitos').value || null,
        estado: document.getElementById('create-proj-estado').value
    };

    try {
        const response = await authFetch(`${API_URL}/admin_projetos.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-create-projeto', 'Projeto criado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-create-projeto');
                loadProjects();
            }, 1500);
        } else {
            showModalAlert('modal-create-projeto', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao criar projeto:', error);
        showModalAlert('modal-create-projeto', 'Erro ao conectar com o servidor', 'error');
    }
}

// EDITAR PROJETO
function toggleEditProjetoTipoOutro() {
    const select = document.getElementById('edit-proj-tipo');
    const group = document.getElementById('edit-proj-tipo-outro-group');
    const input = document.getElementById('edit-proj-tipo-outro');
    
    if (select.value === 'outro') {
        group.style.display = 'block';
        input.required = true;
    } else {
        group.style.display = 'none';
        input.required = false;
        input.value = '';
    }
}

function editProjeto(projId) {
    const proj = currentProjetos.find(p => p.id === projId);
    
    if (!proj) {
        alert('Projeto não encontrado');
        return;
    }

    document.getElementById('edit-proj-id').value = proj.id;
    document.getElementById('edit-proj-nome').value = proj.nome;
    document.getElementById('edit-proj-descricao').value = proj.descricao;
    document.getElementById('edit-proj-descricao-curta').value = proj.descricao_curta || '';
    document.getElementById('edit-proj-localizacao').value = proj.localizacao;
    document.getElementById('edit-proj-data-inicio').value = proj.data_inicio || '';
    document.getElementById('edit-proj-data-fim').value = proj.data_fim || '';
    document.getElementById('edit-proj-organizacao').value = proj.organizacao;
    document.getElementById('edit-proj-responsavel').value = proj.responsavel || '';
    document.getElementById('edit-proj-email').value = proj.contacto_email || '';
    document.getElementById('edit-proj-telefone').value = proj.contacto_telefone || '';
    document.getElementById('edit-proj-website').value = proj.website || '';
    document.getElementById('edit-proj-imagem').value = proj.imagem_url || '';
    document.getElementById('edit-proj-publico').value = proj.publico_alvo || '';
    document.getElementById('edit-proj-destinatario').value = proj.destinatario || 'todos';
    document.getElementById('edit-proj-objetivos').value = proj.objetivos || '';
    document.getElementById('edit-proj-estado').value = proj.estado || 'ativo';
    document.getElementById('edit-proj-tarefas').value = proj.tarefas || '';
    document.getElementById('edit-proj-requisitos').value = proj.requisitos || '';
    
    const tiposPreDefinidos = ['social', 'ambiental', 'educacional', 'saude', 'cultural'];
    
    if (tiposPreDefinidos.includes(proj.tipo)) {
        document.getElementById('edit-proj-tipo').value = proj.tipo;
    } else {
        document.getElementById('edit-proj-tipo').value = 'outro';
        document.getElementById('edit-proj-tipo-outro').value = proj.tipo;
        toggleEditProjetoTipoOutro();
    }

    openModal('modal-edit-projeto');
}

async function submitEditProjeto(event) {
    event.preventDefault();

    const projId = document.getElementById('edit-proj-id').value;
    const tipoSelect = document.getElementById('edit-proj-tipo').value;
    const tipoOutro = document.getElementById('edit-proj-tipo-outro').value;
    const tipoFinal = tipoSelect === 'outro' ? tipoOutro.toLowerCase() : tipoSelect;
    
    const data = {
        id_admin: ADMIN_ID,
        id_projeto: parseInt(projId),
        nome: document.getElementById('edit-proj-nome').value,
        descricao: document.getElementById('edit-proj-descricao').value,
        descricao_curta: document.getElementById('edit-proj-descricao-curta').value || null,
        localizacao: document.getElementById('edit-proj-localizacao').value,
        tipo: tipoFinal,
        data_inicio: document.getElementById('edit-proj-data-inicio').value || null,
        data_fim: document.getElementById('edit-proj-data-fim').value || null,
        organizacao: document.getElementById('edit-proj-organizacao').value,
        responsavel: document.getElementById('edit-proj-responsavel').value || null,
        contacto_email: document.getElementById('edit-proj-email').value || null,
        contacto_telefone: document.getElementById('edit-proj-telefone').value || null,
        website: document.getElementById('edit-proj-website').value || null,
        imagem_url: document.getElementById('edit-proj-imagem').value || null,
        publico_alvo: document.getElementById('edit-proj-publico').value || null,
        destinatario: document.getElementById('edit-proj-destinatario').value,
        objetivos: document.getElementById('edit-proj-objetivos').value || null,
        estado: document.getElementById('edit-proj-estado').value,
        tarefas: document.getElementById('edit-proj-tarefas').value || null,
        requisitos: document.getElementById('edit-proj-requisitos').value || null
    };

    try {
        const response = await authFetch(`${API_URL}/admin_projetos.php`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-edit-projeto', 'Projeto atualizado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-edit-projeto');
                loadProjects();
            }, 1500);
        } else {
            showModalAlert('modal-edit-projeto', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao editar projeto:', error);
        showModalAlert('modal-edit-projeto', 'Erro ao conectar com o servidor', 'error');
    }
}

// ELIMINAR PROJETO
function deleteProjeto(projId) {
    const proj = currentProjetos.find(p => p.id === projId);
    
    if (!proj) {
        alert('Projeto não encontrado');
        return;
    }

    document.getElementById('delete-proj-id').value = proj.id;
    document.getElementById('delete-proj-nome').textContent = proj.nome;
    document.getElementById('delete-proj-organizacao').textContent = proj.organizacao;
    document.getElementById('delete-proj-localizacao').textContent = proj.localizacao;
    document.getElementById('delete-proj-confirm').value = '';

    openModal('modal-delete-projeto');
}

async function submitDeleteProjeto(event) {
    event.preventDefault();

    const confirmText = document.getElementById('delete-proj-confirm').value;
    
    if (confirmText !== 'ELIMINAR') {
        showModalAlert('modal-delete-projeto', 'Por favor, digite "ELIMINAR" para confirmar', 'error');
        return;
    }

    const projId = document.getElementById('delete-proj-id').value;
    const data = {
        id_admin: ADMIN_ID,
        id_projeto: parseInt(projId)
    };

    try {
        const response = await authFetch(`${API_URL}/admin_projetos.php`, {
            method: 'DELETE',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-delete-projeto', 'Projeto eliminado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-delete-projeto');
                loadProjects();
            }, 1500);
        } else {
            showModalAlert('modal-delete-projeto', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao eliminar projeto:', error);
        showModalAlert('modal-delete-projeto', 'Erro ao conectar com o servidor', 'error');
    }
}

function renderProjectsTable(projects, pagination) {
    let html = projects.length > 0 ? `
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nome</th>
                    <th>Organização</th>
                    <th>Tipo</th>
                    <th>Localização</th>
                    <th>Datas</th>
                    <th>Origem</th>
                    <th>Estado</th>
                    <th>Ações</th>
                </tr>
            </thead>
            <tbody>
                ${projects.map(proj => `
                    <tr>
                        <td>${proj.id}</td>
                        <td><strong>${proj.nome}</strong></td>
                        <td>${proj.organizacao || 'N/A'}</td>
                        <td><span class="badge badge-info">${proj.tipo || 'N/A'}</span></td>
                        <td>${proj.localizacao || 'N/A'}</td>
                        <td>
                            ${proj.data_inicio ? new Date(proj.data_inicio).toLocaleDateString('pt-PT') : 'N/A'}
                            ${proj.data_fim ? ' - ' + new Date(proj.data_fim).toLocaleDateString('pt-PT') : ''}
                        </td>
                        <td>${proj.instituicao_nome
                            ? '<span class="badge" style="background: #E3F2FD; color: #1565C0;">' + proj.instituicao_nome + '</span>'
                            : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Admin</span>'}</td>
                        <td><span class="badge badge-${proj.estado === 'ativo' ? 'success' : proj.estado === 'concluido' ? 'info' : 'warning'}">${proj.estado || 'ativo'}</span></td>
                        <td>
                            <div class="action-buttons">
                                ${!proj.instituicao_nome ? `<button class="btn-icon btn-edit" onclick="editProjeto(${proj.id})" title="Editar"><i class="fas fa-edit"></i></button>` : ''}
                                <button class="btn-icon btn-delete" onclick="deleteProjeto(${proj.id})" title="Eliminar"><i class="fas fa-trash"></i></button>
                            </div>
                        </td>
                    </tr>
                `).join('')}
            </tbody>
        </table>
    ` : '<p class="empty-message">Nenhum projeto encontrado</p>';

    html += renderPagination(pagination, 'projects');
    document.getElementById('projects-table').innerHTML = html;
}

        // ============================================
        // DONATIVOS
        // ============================================

let currentDonativos = [];

async function loadDonativos(page = 1) {
    const search = document.getElementById('search-donativos').value;
    const tipo = document.getElementById('filter-donativo-tipo').value;
    const estado = document.getElementById('filter-donativo-estado').value;

    let url = `${API_URL}/admin_donativos.php?id_admin=${ADMIN_ID}&page=${page}&limit=20`;
    if (search) url += `&search=${encodeURIComponent(search)}`;
    if (tipo) url += `&tipo=${encodeURIComponent(tipo)}`;
    if (estado) url += `&estado=${encodeURIComponent(estado)}`;

    try {
        const response = await authFetch(url, {
            headers: { 'Content-Type': 'application/json' }
        });
        const data = await response.json();

        if (data.success) {
            currentDonativos = data.data.donativos;
            renderDonativosTable(data.data.donativos, data.data.pagination);
            if (data.data.categorias) updateFilterOptions('filter-donativo-tipo', data.data.categorias, 'Todos os tipos');
        } else {
            showError('donativos-table', 'Erro ao carregar donativos: ' + data.message);
        }
    } catch (error) {
        console.error('Erro:', error);
        showError('donativos-table', 'Erro ao conectar com o servidor');
    }
}

function renderDonativosTable(donativos, pagination) {
    let html = donativos.length > 0 ? `
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nome</th>
                    <th>Organização</th>
                    <th>Tipo</th>
                    <th>Localização</th>
                    <th>Origem</th>
                    <th>Estado</th>
                    <th>Ações</th>
                </tr>
            </thead>
            <tbody>
                ${donativos.map(don => `
                    <tr>
                        <td>${don.id}</td>
                        <td><strong>${don.nome}</strong></td>
                        <td>${don.organizacao || 'N/A'}</td>
                        <td><span class="badge badge-info">${don.tipo || don.categoria || 'Geral'}</span></td>
                        <td>${don.localizacao || 'N/A'}</td>
                        <td>${don.instituicao_nome
                            ? '<span class="badge" style="background: #E3F2FD; color: #1565C0;">' + don.instituicao_nome + '</span>'
                            : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Admin</span>'}</td>
                        <td><span class="badge badge-${don.estado === 'ativo' ? 'success' : don.estado === 'finalizado' ? 'info' : 'warning'}">${don.estado || 'ativo'}</span></td>
                        <td>
                            <div class="action-buttons">
                                ${!don.instituicao_nome ? `<button class="btn-icon btn-edit" onclick="editDonativo(${don.id})" title="Editar"><i class="fas fa-edit"></i></button>` : ''}
                                <button class="btn-icon btn-delete" onclick="deleteDonativo(${don.id})" title="Eliminar"><i class="fas fa-trash"></i></button>
                            </div>
                        </td>
                    </tr>
                `).join('')}
            </tbody>
        </table>
    ` : '<p class="empty-message">Nenhum donativo encontrado</p>';

    html += renderPagination(pagination, 'donativos');
    document.getElementById('donativos-table').innerHTML = html;
}

function changeDonativosPage(page) {
    loadDonativos(page);
}

function openCreateDonativoModal() {
    document.getElementById('form-create-donativo').reset();
    openModal('modal-create-donativo');
}

async function submitCreateDonativo(event) {
    event.preventDefault();

    const data = {
        id_admin: ADMIN_ID,
        nome: document.getElementById('create-don-nome').value,
        descricao: document.getElementById('create-don-descricao').value,
        descricao_curta: document.getElementById('create-don-descricao-curta').value || null,
        organizacao: document.getElementById('create-don-organizacao').value,
        localizacao: document.getElementById('create-don-localizacao').value,
        tipo: document.getElementById('create-don-tipo').value,
        categoria: document.getElementById('create-don-categoria').value || null,
        itens_precisos: document.getElementById('create-don-itens').value || null,
        como_doar: document.getElementById('create-don-como-doar').value || null,
        horario_recepcao: document.getElementById('create-don-horario').value || null,
        contacto_email: document.getElementById('create-don-email').value,
        contacto_telefone: document.getElementById('create-don-telefone').value || null,
        imagem_url: document.getElementById('create-don-imagem').value || null,
        estado: document.getElementById('create-don-estado').value
    };

    try {
        const response = await authFetch(`${API_URL}/admin_donativos.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-create-donativo', 'Donativo criado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-create-donativo');
                loadDonativos();
            }, 1500);
        } else {
            showModalAlert('modal-create-donativo', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao criar donativo:', error);
        showModalAlert('modal-create-donativo', 'Erro ao conectar com o servidor', 'error');
    }
}

function editDonativo(donId) {
    const don = currentDonativos.find(d => d.id === donId);

    if (!don) {
        alert('Donativo nao encontrado');
        return;
    }

    document.getElementById('edit-don-id').value = don.id;
    document.getElementById('edit-don-nome').value = don.nome;
    document.getElementById('edit-don-descricao').value = don.descricao;
    document.getElementById('edit-don-descricao-curta').value = don.descricao_curta || '';
    document.getElementById('edit-don-organizacao').value = don.organizacao;
    document.getElementById('edit-don-localizacao').value = don.localizacao;
    document.getElementById('edit-don-tipo').value = don.tipo;
    document.getElementById('edit-don-categoria').value = don.categoria || '';
    document.getElementById('edit-don-itens').value = don.itens_precisos || '';
    document.getElementById('edit-don-como-doar').value = don.como_doar || '';
    document.getElementById('edit-don-horario').value = don.horario_recepcao || '';
    document.getElementById('edit-don-email').value = don.contacto_email || '';
    document.getElementById('edit-don-telefone').value = don.contacto_telefone || '';
    document.getElementById('edit-don-imagem').value = don.imagem_url || '';
    document.getElementById('edit-don-estado').value = don.estado || 'ativo';

    openModal('modal-edit-donativo');
}

async function submitEditDonativo(event) {
    event.preventDefault();

    const donId = document.getElementById('edit-don-id').value;

    const data = {
        id_admin: ADMIN_ID,
        id_donativo: parseInt(donId),
        nome: document.getElementById('edit-don-nome').value,
        descricao: document.getElementById('edit-don-descricao').value,
        descricao_curta: document.getElementById('edit-don-descricao-curta').value || null,
        organizacao: document.getElementById('edit-don-organizacao').value,
        localizacao: document.getElementById('edit-don-localizacao').value,
        tipo: document.getElementById('edit-don-tipo').value,
        categoria: document.getElementById('edit-don-categoria').value || null,
        itens_precisos: document.getElementById('edit-don-itens').value || null,
        como_doar: document.getElementById('edit-don-como-doar').value || null,
        horario_recepcao: document.getElementById('edit-don-horario').value || null,
        contacto_email: document.getElementById('edit-don-email').value,
        contacto_telefone: document.getElementById('edit-don-telefone').value || null,
        imagem_url: document.getElementById('edit-don-imagem').value || null,
        estado: document.getElementById('edit-don-estado').value
    };

    try {
        const response = await authFetch(`${API_URL}/admin_donativos.php`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-edit-donativo', 'Donativo atualizado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-edit-donativo');
                loadDonativos();
            }, 1500);
        } else {
            showModalAlert('modal-edit-donativo', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao editar donativo:', error);
        showModalAlert('modal-edit-donativo', 'Erro ao conectar com o servidor', 'error');
    }
}

function deleteDonativo(donId) {
    const don = currentDonativos.find(d => d.id === donId);

    if (!don) {
        alert('Donativo nao encontrado');
        return;
    }

    document.getElementById('delete-don-id').value = don.id;
    document.getElementById('delete-don-nome').textContent = don.nome;
    document.getElementById('delete-don-organizacao').textContent = don.organizacao;
    document.getElementById('delete-don-confirm').value = '';

    openModal('modal-delete-donativo');
}

async function submitDeleteDonativo(event) {
    event.preventDefault();

    const confirmText = document.getElementById('delete-don-confirm').value;
    if (confirmText !== 'ELIMINAR') {
        showModalAlert('modal-delete-donativo', 'Por favor, digite "ELIMINAR" para confirmar', 'error');
        return;
    }

    const donId = document.getElementById('delete-don-id').value;

    try {
        const response = await authFetch(`${API_URL}/admin_donativos.php`, {
            method: 'DELETE',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ id_admin: ADMIN_ID, id_donativo: parseInt(donId) })
        });

        const result = await response.json();

        if (result.success) {
            showModalAlert('modal-delete-donativo', 'Donativo eliminado com sucesso!', 'success');
            setTimeout(() => {
                closeModal('modal-delete-donativo');
                loadDonativos();
            }, 1500);
        } else {
            showModalAlert('modal-delete-donativo', result.message, 'error');
        }
    } catch (error) {
        console.error('Erro ao eliminar donativo:', error);
        showModalAlert('modal-delete-donativo', 'Erro ao conectar com o servidor', 'error');
    }
}

// Event listeners para donativos
document.addEventListener('DOMContentLoaded', function() {
    const searchDonativos = document.getElementById('search-donativos');
    const filterTipo = document.getElementById('filter-donativo-tipo');
    const filterEstado = document.getElementById('filter-donativo-estado');

    if (searchDonativos) {
        let donativoSearchTimeout;
        searchDonativos.addEventListener('input', function() {
            clearTimeout(donativoSearchTimeout);
            donativoSearchTimeout = setTimeout(() => loadDonativos(), 500);
        });
    }
    if (filterTipo) filterTipo.addEventListener('change', () => loadDonativos());
    if (filterEstado) filterEstado.addEventListener('change', () => loadDonativos());
});

        // PARTICIPAÇÕES
async function loadParticipacoes(page = 1) {
    try {
        document.getElementById('participacoes-table').innerHTML = '<div class="loading"><div class="loading-spinner"></div>A carregar participações...</div>';

        const response = await authFetch(`${API_BASE}/admin_get_participacoes.php?status=${currentParticipacoesFilter}&page=${page}`);
        const data = await response.json();

        if (data.success) {
            currentParticipacoes = data.data.participacoes;
            paginationData.participacoes = data.data.pagination || null;
            updateParticipacoesStats(data.data.estatisticas_gerais);
            renderParticipacoesTable(currentParticipacoes, data.data.pagination);
        } else {
            showError('participacoes-table', 'Erro ao carregar participações: ' + data.message);
        }
    } catch (error) {
        console.error('Erro ao carregar participações:', error);
        showError('participacoes-table', 'Erro ao conectar com o servidor');
    }
}

function updateParticipacoesStats(stats) {
    document.getElementById('part-stat-total').textContent = stats.total;
    document.getElementById('part-stat-pendentes').textContent = stats.pendentes;
    document.getElementById('part-stat-aprovadas').textContent = stats.aprovadas;
    document.getElementById('part-stat-rejeitadas').textContent = stats.rejeitadas;
    document.getElementById('part-stat-pontos').textContent = stats.total_pontos_atribuidos;
}

function renderParticipacoesTable(participacoes, pagination) {
    if (participacoes.length === 0) {
        document.getElementById('participacoes-table').innerHTML = '<p class="empty-message">Nenhuma participação encontrada com este filtro.</p>';
        return;
    }

    let html = `
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Utilizador</th>
                    <th>Tipo</th>
                    <th>Atividade</th>
                    <th>Data Participação</th>
                    <th>Data Submissão</th>
                    <th>Status</th>
                    <th>Pontos</th>
                    <th>Ações</th>
                </tr>
            </thead>
            <tbody>
                ${participacoes.map(p => `
                    <tr>
                        <td>${p.id}</td>
                        <td>
                            <strong>${p.utilizador_nome}</strong><br>
                            <small style="color: var(--text-gray);">${p.utilizador_email}</small>
                        </td>
                        <td><span class="badge badge-${p.tipo_badge}">${p.tipo_texto}</span></td>
                        <td>${p.nome_atividade}</td>
                        <td>${p.data_participacao_formatada}</td>
                        <td>${p.data_submissao_formatada}</td>
                        <td><span class="badge badge-${p.status_badge}">${p.status_texto}</span></td>
                        <td><strong>${(p.status === 'rejeitada' || p.estado === 'rejeitada') ? 0 : (p.pontos_atribuir || 5)}</strong></td>
                        <td>
                            <button class="btn btn-view" onclick="viewParticipacoesDetails(${p.id})">
                                Ver Detalhes
                            </button>
                        </td>
                    </tr>
                `).join('')}
            </tbody>
        </table>
    `;

    // Adicionar paginação
    html += renderPagination(pagination, 'participacoes');

    document.getElementById('participacoes-table').innerHTML = html;
}
        function filterParticipacoes(status) {
            currentParticipacoesFilter = status;

            // Atualizar botões ativos
            document.querySelectorAll('.search-bar .btn').forEach(btn => {
                if (btn.id === 'filter-' + status) {
                    btn.style.background = 'linear-gradient(135deg, var(--primary-green) 0%, var(--dark-green) 100%)';
                    btn.style.color = 'white';
                    btn.classList.remove('btn-secondary');
                } else {
                    btn.style.background = '';
                    btn.style.color = '';
                    btn.classList.add('btn-secondary');
                }
            });

            loadParticipacoes();
        }

        function viewParticipacoesDetails(id) {
            currentParticipacao = currentParticipacoes.find(p => p.id === id);
            if (!currentParticipacao) return;

            const isPendente = (currentParticipacao.estado === 'pendente' || currentParticipacao.status === 'pendente');
            const isInstituicao = !!currentParticipacao.instituicao_id;
            const diasPendente = currentParticipacao.pendente_ha_dias || 0;

            let validationSection = '';
            if (isPendente && isInstituicao) {
                // Conteúdo de instituição — admin não valida
                const avisoAtraso = diasPendente >= 7
                    ? `<div style="background:#fff3e0;border-left:4px solid #e65100;padding:10px 14px;border-radius:4px;margin-bottom:12px;">
                           <strong>⚠️ Pendente há ${diasPendente} dias</strong> — Esta participação ainda não foi validada pela instituição.
                           <br><a href="mailto:${currentParticipacao.utilizador_email || ''}" style="color:#e65100;">Contactar utilizador</a>
                       </div>` : '';
                validationSection = `
                    <div class="validation-section">
                        ${avisoAtraso}
                        <div style="background:#e8f5e9;border-left:4px solid #2e7d32;padding:10px 14px;border-radius:4px;">
                            <strong>📋 Gerida pela Instituição</strong><br>
                            Esta participação pertence a um conteúdo de uma instituição e deve ser validada pela própria instituição no separador "Participações" da app.
                        </div>
                        <div class="modal-buttons" style="margin-top:12px;">
                            <button class="btn-cancel" onclick="closeModal('modal-participacao-details')">Fechar</button>
                        </div>
                    </div>
                `;
            } else if (isPendente) {
                validationSection = `
                    <div class="validation-section">
                        <h3>Validar Participação</h3>
                        <div class="form-group">
                            <label class="form-label">Observações do Admin (opcional):</label>
                            <textarea class="form-textarea" id="participacao-observacoes" placeholder="Adicione observações sobre esta participação..."></textarea>
                        </div>
                        <div class="modal-buttons">
                            <button class="btn-approve" onclick="validateParticipacao('aprovar')">
                                Aprovar (+5 pontos)
                            </button>
                            <button class="btn-reject" onclick="validateParticipacao('rejeitar')">
                                Rejeitar
                            </button>
                            <button class="btn-cancel" onclick="closeModal('modal-participacao-details')">Cancelar</button>
                        </div>
                    </div>
                `;
            } else {
                let validationInfo = `
                    <div class="detail-item">
                        <div class="detail-label">Data de Validação:</div>
                        <div class="detail-value">${currentParticipacao.data_validacao_formatada || 'N/A'}</div>
                    </div>
                `;
                if (currentParticipacao.observacoes_admin) {
                    validationInfo += `
                        <div class="detail-item">
                            <div class="detail-label">Observações do Admin:</div>
                            <div class="detail-value">${currentParticipacao.observacoes_admin}</div>
                        </div>
                    `;
                }
                validationSection = `
                    <div class="validation-section">
                        <h3>Informações de Validação</h3>
                        ${validationInfo}
                        <div class="modal-buttons">
                            <button class="btn-cancel" onclick="closeModal('modal-participacao-details')">Fechar</button>
                        </div>
                    </div>
                `;
            }

            const content = `
                <div class="detail-grid">
                    <div class="detail-item">
                        <div class="detail-label">Utilizador:</div>
                        <div class="detail-value">
                            <strong>${currentParticipacao.utilizador_nome}</strong><br>
                            ${currentParticipacao.utilizador_email}<br>
                            <small>Pontos totais: ${currentParticipacao.utilizador_pontos_totais}</small>
                        </div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Tipo:</div>
                        <div class="detail-value">
                            <span class="badge badge-${currentParticipacao.tipo_badge}">${currentParticipacao.tipo_texto}</span>
                        </div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Nome da Atividade:</div>
                        <div class="detail-value">${currentParticipacao.nome_atividade}</div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Data de Participação:</div>
                        <div class="detail-value">${currentParticipacao.data_participacao_formatada}</div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Descrição da Atividade:</div>
                        <div class="detail-value">${currentParticipacao.descricao_atividade}</div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Status:</div>
                        <div class="detail-value">
                            <span class="badge badge-${currentParticipacao.status_badge}">${currentParticipacao.status_texto}</span>
                        </div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Pontos:</div>
<div class="detail-value"><strong>${(currentParticipacao.status === 'rejeitada' || currentParticipacao.estado === 'rejeitada') ? '0 (rejeitada)' : (currentParticipacao.estado === 'pendente' || currentParticipacao.status === 'pendente') ? (currentParticipacao.pontos_atribuir || 5) + ' (pendente)' : '+' + (currentParticipacao.pontos_atribuir || currentParticipacao.pontos_atribuidos || 5) + ' atribuídos'}</strong></div>
                    </div>
                </div>

                <div class="photo-container">
    <h3 style="color: var(--primary-green); margin-bottom: 15px;">Foto Comprovativo</h3>
    <a href="${currentParticipacao.foto_url}" target="_blank" style="display: block; text-align: center;">
        <img src="${currentParticipacao.foto_url}" alt="Foto comprovativo" 
             style="cursor: pointer; transition: transform 0.3s ease;"
             onmouseover="this.style.transform='scale(1.05)'"
             onmouseout="this.style.transform='scale(1)'"
             onerror="this.src='data:image/svg+xml,%3Csvg xmlns=\'http://www.w3.org/2000/svg\' width=\'400\' height=\'300\'%3E%3Crect fill=\'%23ddd\' width=\'400\' height=\'300\'/%3E%3Ctext fill=\'%23999\' x=\'50%25\' y=\'50%25\' text-anchor=\'middle\' dy=\'.3em\'%3EImagem não disponível%3C/text%3E%3C/svg%3E'">
    </a>
    <p style="text-align: center; margin-top: 10px; color: var(--text-gray);">
        <small>Clique para ampliar numa nova janela</small>
    </p>
</div>


                ${validationSection}
            `;

            document.getElementById('participacao-details-content').innerHTML = content;
            openModal('modal-participacao-details');
        }

        async function validateParticipacao(acao) {
            if (!currentParticipacao) return;

            const observacoes = document.getElementById('participacao-observacoes')?.value || null;

            if (!confirm(`Tem a certeza que deseja ${acao} esta participação?`)) {
                return;
            }

            try {
                const response = await authFetch(`${API_BASE}/admin_validar_participacao.php`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        participacao_id: currentParticipacao.id,
                        acao: acao,
                        observacoes: observacoes
                    })
                });

                const data = await response.json();

                if (data.success) {
                    showParticipacoesAlert(data.message, 'success');
                    closeModal('modal-participacao-details');
                    loadParticipacoes();
                } else {
                    showModalAlert('modal-participacao-details', 'Erro: ' + data.message, 'error');
                }
            } catch (error) {
                showModalAlert('modal-participacao-details', 'Erro de conexão: ' + error.message, 'error');
            }
        }

        
        function renderPagination(pagination, type) {
    if (!pagination || pagination.total_pages <= 1) return '';
    
    const currentPageNum = pagination.current_page;
    const totalPages = pagination.total_pages;
    const totalItems = pagination.total_items;
    const perPage = pagination.per_page;
    
    const startItem = ((currentPageNum - 1) * perPage) + 1;
    const endItem = Math.min(currentPageNum * perPage, totalItems);
    
    let html = '<div class="pagination-container">';
    html += `<div class="pagination-info">Mostrando ${startItem}-${endItem} de ${totalItems}</div>`;
    html += '<div class="pagination">';
    html += `<button ${currentPageNum === 1 ? 'disabled' : ''} onclick="changePage('${type}', ${currentPageNum - 1})">← Anterior</button>`;
    
    if (currentPageNum > 3) {
        html += `<button onclick="changePage('${type}', 1)">1</button>`;
        if (currentPageNum > 4) {
            html += '<span class="dots">...</span>';
        }
    }
    
    for (let i = Math.max(1, currentPageNum - 2); i <= Math.min(totalPages, currentPageNum + 2); i++) {
        html += `<button class="${i === currentPageNum ? 'active' : ''}" onclick="changePage('${type}', ${i})">${i}</button>`;
    }
    
    if (currentPageNum < totalPages - 2) {
        if (currentPageNum < totalPages - 3) {
            html += '<span class="dots">...</span>';
        }
        html += `<button onclick="changePage('${type}', ${totalPages})">${totalPages}</button>`;
    }
    
    html += `<button ${currentPageNum === totalPages ? 'disabled' : ''} onclick="changePage('${type}', ${currentPageNum + 1})">Próximo →</button>`;
    html += '</div></div>';
    return html;
}

function changePage(type, page) {
    currentPage[type] = page;
    
    switch(type) {
        case 'users': loadUsers(page); break;
        case 'events': loadEvents(page); break;
        case 'volunteering': loadVolunteering(page); break;
        case 'projects': loadProjects(page); break;
        case 'donativos': loadDonativos(page); break;
        case 'participacoes': loadParticipacoes(page); break;
        case 'sugestoes': loadSugestoes(page); break;
        case 'reportes': loadReportes(page); break;
    }
}
        
        // Atualizar dropdown de categorias dinamicamente
        function updateFilterOptions(selectId, categorias, defaultLabel) {
            const select = document.getElementById(selectId);
            if (!select) return;
            const currentValue = select.value;
            const options = [`<option value="">${defaultLabel}</option>`];
            categorias.forEach(cat => {
                const label = cat.charAt(0).toUpperCase() + cat.slice(1);
                options.push(`<option value="${cat}"${cat === currentValue ? ' selected' : ''}>${label}</option>`);
            });
            select.innerHTML = options.join('');
        }

        function showError(elementId, message) {
            document.getElementById(elementId).innerHTML = `
                <div class="error-message">
                    <strong><i class="fas fa-times-circle" style="margin-right:6px;"></i>Erro</strong><br>
                    ${message}
                </div>
            `;
        }

        // PESQUISA COM DEBOUNCE
        let searchTimeout;
        document.getElementById('search-users').addEventListener('input', () => {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(loadUsers, 500);
        });

        document.getElementById('search-events').addEventListener('input', () => {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(loadEvents, 500);
        });

        document.getElementById('search-volunteering').addEventListener('input', () => {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(loadVolunteering, 500);
        });

        document.getElementById('search-projects').addEventListener('input', () => {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(loadProjects, 500);
        });

        document.getElementById('filter-user-type').addEventListener('change', loadUsers);
        document.getElementById('filter-event-status').addEventListener('change', loadEvents);
        document.getElementById('filter-event-category').addEventListener('change', loadEvents);
        document.getElementById('filter-volunteering-category').addEventListener('change', loadVolunteering);
        document.getElementById('filter-volunteering-estado').addEventListener('change', loadVolunteering);
        document.getElementById('filter-project-category').addEventListener('change', loadProjects);
        document.getElementById('filter-project-estado').addEventListener('change', loadProjects);


        // FECHAR MODAL COM ESC
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape') {
                const activeModal = document.querySelector('.modal-overlay.active');
                if (activeModal) {
                    closeModal(activeModal.id);
                }
            }
        });

        // FECHAR MODAL CLICANDO FORA
        document.querySelectorAll('.modal-overlay').forEach(overlay => {
            overlay.addEventListener('click', (e) => {
                if (e.target === overlay) {
                    closeModal(overlay.id);
                }
            });
        });

        // CARREGAR AO INICIAR
        document.addEventListener('DOMContentLoaded', () => {
            loadDashboard();
        });
        // MENU ADMIN
        function toggleAdminMenu() {
            const dd = document.getElementById('admin-dropdown');
            dd.style.display = dd.style.display === 'none' ? 'block' : 'none';
        }
        document.addEventListener('click', function(e) {
            const info = document.querySelector('.user-info');
            const dd = document.getElementById('admin-dropdown');
            if (!info.contains(e.target)) dd.style.display = 'none';
        });

        // ========== INSTITUIÇÕES ==========

        async function loadInstituicoes(page = 1) {
            const search = document.getElementById('search-instituicoes').value;
            const status = document.getElementById('filter-instituicao-status').value;

            let url = `${API_URL}/admin_instituicoes.php?id_admin=${ADMIN_ID}&page=${page}&limit=10`;
            if (search) url += `&search=${encodeURIComponent(search)}`;
            if (status) url += `&status=${status}`;

            try {
                const response = await authFetch(url);
                const text = await response.text();
                console.log('Instituições response:', text.substring(0, 300));

                let result;
                try {
                    result = JSON.parse(text);
                } catch (parseError) {
                    console.error('Erro ao parsear JSON:', parseError);
                    showInstituicoesAlert('Erro na resposta do servidor', 'error');
                    renderInstituicoesTable([]);
                    return;
                }

                if (result.success && result.data) {
                    currentInstituicoes = result.data.instituicoes || [];
                    renderInstituicoesTable(currentInstituicoes);

                    // Atualizar estatísticas
                    const stats = result.data.estatisticas || {};
                    document.getElementById('inst-stat-total').textContent = stats.total || 0;
                    document.getElementById('inst-stat-pendentes').textContent = stats.pendentes || 0;
                    document.getElementById('inst-stat-aprovadas').textContent = stats.aprovadas || 0;
                    document.getElementById('inst-stat-rejeitadas').textContent = stats.rejeitadas || 0;

                    // Pagination
                    const pagination = result.data.pagination;
                    if (pagination) {
                        currentPage.instituicoes = pagination.page;
                        paginationData.instituicoes = pagination;
                    }
                } else {
                    showInstituicoesAlert(result.message || 'Erro ao carregar', 'error');
                    renderInstituicoesTable([]);
                }
            } catch (error) {
                console.error('Erro ao carregar instituições:', error);
                showInstituicoesAlert('Erro de conexão: ' + error.message, 'error');
                renderInstituicoesTable([]);
            }
        }

        // Menu dropdown para ações de instituições
        function toggleInstMenu(instId) {
            closeInstMenus();
            const menu = document.getElementById('inst-menu-' + instId);
            if (menu) {
                menu.style.display = menu.style.display === 'none' ? 'block' : 'none';
            }
        }

        function closeInstMenus() {
            document.querySelectorAll('[id^="inst-menu-"]').forEach(el => {
                el.style.display = 'none';
            });
        }

        // Fechar menus ao clicar fora
        document.addEventListener('click', function(e) {
            if (!e.target.closest('[onclick*="toggleInstMenu"]') && !e.target.closest('[id^="inst-menu-"]')) {
                closeInstMenus();
            }
        });

        function renderInstituicoesTable(instituicoes) {
            const container = document.getElementById('instituicoes-table');

            if (!instituicoes || instituicoes.length === 0) {
                container.innerHTML = '<p class="empty-message">Nenhuma instituição encontrada</p>';
                return;
            }

            const html = `
                <table class="table">
                    <thead>
                        <tr>
                            <th>Instituição</th>
                            <th>Responsável</th>
                            <th>Tipo</th>
                            <th>Conteúdos</th>
                            <th>Status</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${instituicoes.map(inst => {
                            const statusBadge = getInstituicaoStatusBadge(inst.status);
                            const totalConteudos = (parseInt(inst.total_eventos) || 0) +
                                                   (parseInt(inst.total_voluntariados) || 0) +
                                                   (parseInt(inst.total_projetos) || 0) +
                                                   (parseInt(inst.total_donativos) || 0);
                            const tipoFormatado = formatTipoInstituicao(inst.tipo_instituicao);
                            return `
                                <tr>
                                    <td>
                                        <div style="display: flex; align-items: center; gap: 12px;">
                                            <div style="width: 40px; height: 40px; background: var(--bg-light); border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 20px;">
                                                ${inst.logo ? `<img src="${inst.logo}" style="width: 100%; height: 100%; object-fit: cover; border-radius: 8px;">` : '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="var(--primary-green)" stroke-width="2"><path d="M3 21h18M5 21V7l8-4v18M19 21V11l-6-4M9 9v.01M9 13v.01M9 17v.01"/></svg>'}
                                            </div>
                                            <div>
                                                <div style="font-weight: 600;">${inst.nome}</div>
                                                <div style="font-size: 12px; color: var(--text-gray);">${inst.email}</div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>${inst.nome_responsavel || '-'}</td>
                                    <td>${tipoFormatado}</td>
                                    <td>
                                        <span style="cursor: pointer; text-decoration: underline; color: var(--primary-green);" onclick="openInstituicaoConteudos(${inst.id}, '${inst.nome}')">
                                            ${totalConteudos} conteúdo(s)
                                        </span>
                                        <div style="font-size: 11px; color: var(--text-gray);">
                                            E: ${inst.total_eventos || 0} | V: ${inst.total_voluntariados || 0} | P: ${inst.total_projetos || 0} | D: ${inst.total_donativos || 0}
                                        </div>
                                    </td>
                                    <td>${statusBadge}</td>
                                    <td>
                                        <div style="position: relative; display: inline-block;">
                                            <button class="btn-icon btn-edit" onclick="toggleInstMenu(${inst.id})" title="Ações" style="font-size: 18px; padding: 6px 10px; letter-spacing: 2px; font-weight: bold;">...</button>
                                            <div id="inst-menu-${inst.id}" style="display: none; position: absolute; right: 0; top: 100%; background: white; border: 1px solid #e0e0e0; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15); z-index: 100; min-width: 180px; overflow: hidden;">
                                                <div onclick="openInstituicaoDetails(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #333; border-bottom: 1px solid #f0f0f0; transition: background 0.15s;" onmouseover="this.style.background='#f5f5f5'" onmouseout="this.style.background='white'">
                                                    Ver detalhes
                                                </div>
                                                ${inst.status === 'pendente' ? `
                                                    <div onclick="openAprovarInstituicaoModal(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #2E7D32; border-bottom: 1px solid #f0f0f0; transition: background 0.15s;" onmouseover="this.style.background='#E8F5E9'" onmouseout="this.style.background='white'">
                                                        Aprovar Conta
                                                    </div>
                                                    <div onclick="openRejeitarInstituicaoModal(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #C62828; border-bottom: 1px solid #f0f0f0; transition: background 0.15s;" onmouseover="this.style.background='#FFEBEE'" onmouseout="this.style.background='white'">
                                                        Rejeitar Conta
                                                    </div>
                                                ` : ''}
                                                ${inst.status === 'rejeitado' ? `
                                                    <div onclick="reativarInstituicao(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #1565C0; border-bottom: 1px solid #f0f0f0; transition: background 0.15s;" onmouseover="this.style.background='#E3F2FD'" onmouseout="this.style.background='white'">
                                                        Reativar Conta
                                                    </div>
                                                ` : ''}
                                                ${inst.status === 'aprovado' ? `
                                                    <div onclick="openInstituicaoConteudos(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #E65100; border-bottom: 1px solid #f0f0f0; transition: background 0.15s;" onmouseover="this.style.background='#FFF3E0'" onmouseout="this.style.background='white'">
                                                        Gerir Conteúdos
                                                    </div>
                                                ` : ''}
                                                <div onclick="openEliminarInstituicaoModal(${inst.id}); closeInstMenus();" style="padding: 10px 16px; cursor: pointer; font-size: 13px; color: #C62828; transition: background 0.15s;" onmouseover="this.style.background='#FFEBEE'" onmouseout="this.style.background='white'">
                                                    Eliminar
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                </tr>
                            `;
                        }).join('')}
                    </tbody>
                </table>
            `;

            container.innerHTML = html;
        }

        function getInstituicaoStatusBadge(status) {
            switch (status) {
                case 'aprovado':
                    return '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Aprovada</span>';
                case 'pendente':
                    return '<span class="badge" style="background: #FFF3E0; color: #EF6C00;">Pendente</span>';
                case 'rejeitado':
                    return '<span class="badge" style="background: #FFEBEE; color: #C62828;">Rejeitada</span>';
                default:
                    return '<span class="badge">' + status + '</span>';
            }
        }

        function formatTipoInstituicao(tipo) {
            const tipos = {
                'ong': 'ONG',
                'associacao': 'Associação',
                'ipss': 'IPSS',
                'junta': 'Junta de Freguesia',
                'fundacao': 'Fundação',
                'informal': 'Grupo Informal',
                'empresa': 'Empresa',
                'cooperativa': 'Cooperativa',
                'entidade_publica': 'Entidade Pública',
                'outro': 'Outro'
            };
            return tipos[tipo] || tipo || '-';
        }

        function showInstituicoesAlert(message, type = 'success') {
            const container = document.getElementById('instituicoes-alert');
            const alertClass = type === 'success' ? 'alert-success' : 'alert-error';
            const icon = type === 'success'
                ? '<i class="fas fa-check-circle" style="margin-right:6px;"></i>'
                : '<i class="fas fa-times-circle" style="margin-right:6px;"></i>';
            container.innerHTML = `<div class="alert ${alertClass}">${icon}${message}</div>`;
            setTimeout(() => container.innerHTML = '', 5000);
        }

        async function openInstituicaoDetails(id) {
            const inst = currentInstituicoes.find(i => i.id == id);
            if (!inst) return;

            const areasAtuacao = inst.areas_atuacao && Array.isArray(inst.areas_atuacao)
                ? inst.areas_atuacao.join(', ')
                : (inst.areas_atuacao || 'Não definidas');

            const content = `
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div>
                        <h4 style="margin-bottom: 12px; color: var(--primary-green);">Informações Básicas</h4>
                        <p><strong>Nome:</strong> ${inst.nome}</p>
                        <p><strong>Email:</strong> ${inst.email}</p>
                        <p><strong>Telefone:</strong> ${inst.telefone || '-'}</p>
                        <p><strong>NIF:</strong> ${inst.nif || '-'}</p>
                        <p><strong>Website:</strong> ${inst.website ? `<a href="${inst.website}" target="_blank">${inst.website}</a>` : '-'}</p>
                        <p><strong>Morada:</strong> ${inst.morada || '-'}</p>
                    </div>
                    <div>
                        <h4 style="margin-bottom: 12px; color: var(--primary-green);">Detalhes</h4>
                        <p><strong>Tipo:</strong> ${formatTipoInstituicao(inst.tipo_instituicao)}</p>
                        <p><strong>Áreas de Atuação:</strong> ${areasAtuacao}</p>
                        <p><strong>Responsável:</strong> ${inst.nome_responsavel || '-'}</p>
                        <p><strong>Email Responsável:</strong> ${inst.email_responsavel || '-'}</p>
                        <p><strong>Tel. Responsável:</strong> ${inst.telefone_responsavel || '-'}</p>
                    </div>
                </div>

                <div style="margin-top: 20px;">
                    <h4 style="margin-bottom: 12px; color: var(--primary-green);">Descrição</h4>
                    <p style="background: var(--bg-light); padding: 12px; border-radius: 8px;">${inst.descricao || 'Sem descrição'}</p>
                </div>

                <div style="margin-top: 20px; display: flex; gap: 20px;">
                    <div style="flex: 1; background: var(--bg-light); padding: 16px; border-radius: 8px; text-align: center;">
                        <div style="font-size: 24px; font-weight: bold; color: var(--primary-green);">${inst.total_eventos || 0}</div>
                        <div style="font-size: 12px; color: var(--text-gray);">Eventos</div>
                    </div>
                    <div style="flex: 1; background: var(--bg-light); padding: 16px; border-radius: 8px; text-align: center;">
                        <div style="font-size: 24px; font-weight: bold; color: var(--primary-green);">${inst.total_voluntariados || 0}</div>
                        <div style="font-size: 12px; color: var(--text-gray);">Voluntariados</div>
                    </div>
                    <div style="flex: 1; background: var(--bg-light); padding: 16px; border-radius: 8px; text-align: center;">
                        <div style="font-size: 24px; font-weight: bold; color: var(--primary-green);">${inst.total_projetos || 0}</div>
                        <div style="font-size: 12px; color: var(--text-gray);">Projetos</div>
                    </div>
                    <div style="flex: 1; background: var(--bg-light); padding: 16px; border-radius: 8px; text-align: center;">
                        <div style="font-size: 24px; font-weight: bold; color: var(--primary-green);">${inst.total_donativos || 0}</div>
                        <div style="font-size: 12px; color: var(--text-gray);">Donativos</div>
                    </div>
                </div>

                <div style="margin-top: 20px; padding: 12px; border-radius: 8px; background: ${inst.status === 'aprovado' ? '#E8F5E9' : inst.status === 'rejeitado' ? '#FFEBEE' : '#FFF3E0'};">
                    <strong>Status:</strong> ${getInstituicaoStatusBadge(inst.status)}
                    ${inst.motivo_rejeicao ? `<p style="margin-top: 8px;"><strong>Motivo rejeição:</strong> ${inst.motivo_rejeicao}</p>` : ''}
                </div>

                <div style="margin-top: 20px; text-align: right;">
                    <span style="font-size: 12px; color: var(--text-gray);">Registada em: ${formatDate(inst.criado_em)}</span>
                </div>
            `;

            document.getElementById('instituicao-details-content').innerHTML = content;
            openModal('modal-instituicao-details');
        }

        function formatDate(dateStr) {
            if (!dateStr) return '-';
            const date = new Date(dateStr);
            return date.toLocaleDateString('pt-PT', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' });
        }

        function openAprovarInstituicaoModal(id) {
            const inst = currentInstituicoes.find(i => i.id == id);
            if (!inst) return;

            document.getElementById('aprovar-inst-id').value = id;
            document.getElementById('aprovar-inst-nome').textContent = inst.nome;
            document.getElementById('aprovar-inst-email').textContent = inst.email;
            document.getElementById('aprovar-inst-responsavel').textContent = inst.nome_responsavel || '-';

            openModal('modal-aprovar-instituicao');
        }

        async function submitAprovarInstituicao() {
            const id = document.getElementById('aprovar-inst-id').value;

            try {
                const response = await authFetch(`${API_URL}/admin_instituicoes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        id_admin: ADMIN_ID,
                        id_instituicao: parseInt(id),
                        action: 'aprovar'
                    })
                });

                const result = await response.json();

                if (result.success) {
                    closeModal('modal-aprovar-instituicao');
                    showInstituicoesAlert('Instituição aprovada com sucesso!', 'success');
                    loadInstituicoes();
                } else {
                    showModalAlert('modal-aprovar-instituicao', result.message, 'error');
                }
            } catch (error) {
                showModalAlert('modal-aprovar-instituicao', 'Erro de conexão', 'error');
            }
        }

        function openRejeitarInstituicaoModal(id) {
            const inst = currentInstituicoes.find(i => i.id == id);
            if (!inst) return;

            document.getElementById('rejeitar-inst-id').value = id;
            document.getElementById('rejeitar-inst-nome').textContent = inst.nome;
            document.getElementById('rejeitar-inst-email').textContent = inst.email;
            document.getElementById('rejeitar-inst-motivo').value = '';

            openModal('modal-rejeitar-instituicao');
        }

        async function submitRejeitarInstituicao() {
            const id = document.getElementById('rejeitar-inst-id').value;
            const motivo = document.getElementById('rejeitar-inst-motivo').value.trim();

            if (!motivo) {
                showModalAlert('modal-rejeitar-instituicao', 'Indique o motivo da rejeição', 'error');
                return;
            }

            try {
                const response = await authFetch(`${API_URL}/admin_instituicoes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        id_admin: ADMIN_ID,
                        id_instituicao: parseInt(id),
                        action: 'rejeitar',
                        motivo_rejeicao: motivo
                    })
                });

                const result = await response.json();

                if (result.success) {
                    closeModal('modal-rejeitar-instituicao');
                    showInstituicoesAlert('Instituição rejeitada', 'success');
                    loadInstituicoes();
                } else {
                    showModalAlert('modal-rejeitar-instituicao', result.message, 'error');
                }
            } catch (error) {
                showModalAlert('modal-rejeitar-instituicao', 'Erro de conexão', 'error');
            }
        }

        async function reativarInstituicao(id) {
            if (!confirm('Reativar esta instituição?')) return;

            try {
                const response = await authFetch(`${API_URL}/admin_instituicoes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        id_admin: ADMIN_ID,
                        id_instituicao: id,
                        action: 'reativar'
                    })
                });

                const result = await response.json();

                if (result.success) {
                    showInstituicoesAlert('Instituição reativada!', 'success');
                    loadInstituicoes();
                } else {
                    showInstituicoesAlert(result.message, 'error');
                }
            } catch (error) {
                showInstituicoesAlert('Erro de conexão', 'error');
            }
        }

        function openEliminarInstituicaoModal(id) {
            const inst = currentInstituicoes.find(i => i.id == id);
            if (!inst) return;

            document.getElementById('eliminar-inst-id').value = id;
            document.getElementById('eliminar-inst-nome').textContent = inst.nome;
            document.getElementById('eliminar-inst-email').textContent = inst.email;

            openModal('modal-eliminar-instituicao');
        }

        async function submitEliminarInstituicao() {
            const id = document.getElementById('eliminar-inst-id').value;

            try {
                const response = await authFetch(`${API_URL}/admin_instituicoes.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        id_admin: ADMIN_ID,
                        id_instituicao: parseInt(id)
                    })
                });

                const result = await response.json();

                if (result.success) {
                    closeModal('modal-eliminar-instituicao');
                    showInstituicoesAlert('Instituição eliminada', 'success');
                    loadInstituicoes();
                } else {
                    showModalAlert('modal-eliminar-instituicao', result.message, 'error');
                }
            } catch (error) {
                showModalAlert('modal-eliminar-instituicao', 'Erro de conexão', 'error');
            }
        }

        // ========== CONTEÚDOS DA INSTITUIÇÃO ==========

        async function openInstituicaoConteudos(id, nome) {
            document.getElementById('conteudos-inst-id').value = id;
            document.getElementById('conteudos-inst-nome').textContent = nome;
            document.getElementById('filter-inst-conteudo-tipo').value = '';
            document.getElementById('filter-inst-conteudo-status').value = '';

            openModal('modal-instituicao-conteudos');
            await loadInstituicaoConteudos(id);
        }

        async function loadInstituicaoConteudos(id, tipo = null, status = null) {
            const container = document.getElementById('instituicao-conteudos-list');
            container.innerHTML = '<div class="loading"><div class="loading-spinner"></div>A carregar...</div>';

            let url = `${API_URL}/admin_instituicoes.php?id_admin=${ADMIN_ID}&action=conteudos&instituicao_id=${id}`;
            if (tipo) url += `&tipo=${tipo}`;
            if (status) url += `&status_conteudo=${status}`;

            try {
                const response = await authFetch(url);
                const result = await response.json();

                if (result.success) {
                    currentInstituicaoConteudos = result.data.conteudos;
                    renderInstituicaoConteudos(currentInstituicaoConteudos);
                } else {
                    container.innerHTML = `<div class="alert alert-error">${result.message}</div>`;
                }
            } catch (error) {
                container.innerHTML = '<div class="alert alert-error">Erro de conexão</div>';
            }
        }

        function filterInstituicaoConteudos() {
            const id = document.getElementById('conteudos-inst-id').value;
            const tipo = document.getElementById('filter-inst-conteudo-tipo').value;
            const status = document.getElementById('filter-inst-conteudo-status').value;
            loadInstituicaoConteudos(id, tipo || null, status || null);
        }

        function renderInstituicaoConteudos(conteudos) {
            const container = document.getElementById('instituicao-conteudos-list');

            if (conteudos.length === 0) {
                container.innerHTML = '<p class="empty-message">Nenhum conteúdo encontrado</p>';
                return;
            }

            const html = conteudos.map(c => {
                const statusBadge = getConteudoStatusBadge(c.status);
                const tipoLabel = c.tipo_conteudo.charAt(0).toUpperCase() + c.tipo_conteudo.slice(1);
                const safeNome = (c.nome || '').replace(/'/g, "\\'").replace(/"/g, '&quot;');
                const conteudoDataAttr = encodeURIComponent(JSON.stringify(c));

                return `
                    <div style="background: white; border: 1px solid var(--border-color); border-radius: 8px; padding: 16px; margin-bottom: 12px;">
                        <div style="display: flex; justify-content: space-between; align-items: start; gap: 16px;">
                            <div style="flex: 1;">
                                <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 8px;">
                                    <span style="font-size: 11px; background: var(--bg-light); padding: 2px 8px; border-radius: 4px; font-weight: 600;">${tipoLabel}</span>
                                    ${statusBadge}
                                </div>
                                <h4 style="margin-bottom: 6px;">${c.nome}</h4>
                                <p style="font-size: 13px; color: var(--text-gray); margin-bottom: 8px;">${c.descricao ? c.descricao.substring(0, 100) + '...' : '-'}</p>
                                ${c.mensagem_admin ? `<p style="font-size: 12px; color: #C62828; background: #FFEBEE; padding: 8px; border-radius: 6px;"><strong>Admin:</strong> ${c.mensagem_admin}</p>` : ''}
                                <p style="font-size: 11px; color: var(--text-gray); margin-top: 8px;">Criado: ${formatDate(c.data_criacao)}</p>
                            </div>
                            <div style="display: flex; flex-direction: column; gap: 6px;">
                                ${c.status === 'pendente' ? `
                                    <button class="btn btn-primary" style="font-size: 12px; padding: 6px 12px;" onclick="openConteudoAcao(${c.id}, '${c.tipo_conteudo}', '${safeNome}', 'aprovar')">Aprovar</button>
                                    <button class="btn" style="font-size: 12px; padding: 6px 12px; background: var(--error); color: white;" onclick="openConteudoAcao(${c.id}, '${c.tipo_conteudo}', '${safeNome}', 'rejeitar')">Rejeitar</button>
                                ` : ''}
                                <button class="btn btn-secondary" style="font-size: 12px; padding: 6px 12px;" onclick="openConteudoDetalhes('${conteudoDataAttr}')">Ver Detalhes</button>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');

            container.innerHTML = html;
        }

        function getConteudoStatusBadge(status) {
            switch (status) {
                case 'aprovado':
                    return '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Aprovado</span>';
                case 'pendente':
                    return '<span class="badge" style="background: #FFF3E0; color: #EF6C00;">Pendente</span>';
                case 'rejeitado':
                    return '<span class="badge" style="background: #FFEBEE; color: #C62828;">Rejeitado</span>';
                default:
                    return '<span class="badge">' + status + '</span>';
            }
        }

        function openConteudoAcao(id, tipoConteudo, nome, action) {
            document.getElementById('conteudo-acao-id').value = id;
            document.getElementById('conteudo-acao-tipo-conteudo').value = tipoConteudo;
            document.getElementById('conteudo-acao-action').value = action;
            document.getElementById('conteudo-acao-nome').textContent = nome;
            document.getElementById('conteudo-acao-tipo').textContent = tipoConteudo.charAt(0).toUpperCase() + tipoConteudo.slice(1);
            document.getElementById('conteudo-acao-mensagem').value = '';

            const mensagemGroup = document.getElementById('conteudo-mensagem-group');
            const btn = document.getElementById('conteudo-acao-btn');
            const title = document.getElementById('conteudo-acao-title');

            if (action === 'aprovar') {
                title.textContent = 'Aprovar Conteúdo';
                btn.textContent = 'Aprovar';
                btn.style.background = 'var(--primary-green)';
                mensagemGroup.style.display = 'none';
            } else {
                title.textContent = 'Rejeitar Conteúdo';
                btn.textContent = 'Rejeitar';
                btn.style.background = 'var(--error)';
                mensagemGroup.style.display = 'block';
            }

            openModal('modal-conteudo-acao');
        }

        async function submitConteudoAcao() {
            const id = document.getElementById('conteudo-acao-id').value;
            const tipoConteudo = document.getElementById('conteudo-acao-tipo-conteudo').value;
            const action = document.getElementById('conteudo-acao-action').value;
            const mensagem = document.getElementById('conteudo-acao-mensagem').value.trim();

            const actionName = action === 'aprovar' ? 'aprovar_conteudo' : 'rejeitar_conteudo';

            try {
                const response = await authFetch(`${API_URL}/admin_instituicoes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        id_admin: ADMIN_ID,
                        action: actionName,
                        tipo_conteudo: tipoConteudo,
                        conteudo_id: parseInt(id),
                        mensagem_admin: mensagem || null
                    })
                });

                const result = await response.json();

                if (result.success) {
                    closeModal('modal-conteudo-acao');
                    const actionLabel = action === 'aprovar' ? 'aprovado' : 'rejeitado';
                    showTabAlert('instituicao-conteudos-alert', `Conteúdo ${actionLabel} com sucesso!`, 'success');
                    // Recarregar conteúdos
                    const instId = document.getElementById('conteudos-inst-id').value;
                    loadInstituicaoConteudos(instId);
                    // Recarregar lista principal também
                    loadInstituicoes();
                } else {
                    showModalAlert('modal-conteudo-acao', result.message, 'error');
                }
            } catch (error) {
                showModalAlert('modal-conteudo-acao', 'Erro de conexão', 'error');
            }
        }

        // ========== VER DETALHES DO CONTEUDO ==========

        function openConteudoDetalhes(encodedData) {
            const c = JSON.parse(decodeURIComponent(encodedData));
            const tipoLabel = c.tipo_conteudo.charAt(0).toUpperCase() + c.tipo_conteudo.slice(1);

            document.getElementById('conteudo-detalhes-title').textContent = `Detalhes: ${tipoLabel}`;

            // Campos a esconder (internos)
            const hiddenFields = ['id', 'instituicao_id', 'tipo_conteudo', 'data_atualizacao', 'data_criacao_norm', 'deleted_at'];

            // Labels legíveis para os campos
            const fieldLabels = {
                'nome': 'Nome / Título',
                'descricao': 'Descrição',
                'descricao_curta': 'Descrição Curta',
                'localizacao': 'Localização',
                'tipo': 'Tipo / Categoria',
                'categoria': 'Categoria',
                'data': 'Data',
                'hora': 'Hora',
                'data_inicio': 'Data de Início',
                'data_fim': 'Data de Fim',
                'horario': 'Horário',
                'duracao_estimada': 'Duração Estimada',
                'vagas_disponiveis': 'Vagas Disponíveis',
                'vagas_totais': 'Vagas Totais',
                'responsavel': 'Responsável',
                'organizacao': 'Organização',
                'contacto_email': 'Email de Contacto',
                'contacto_telefone': 'Telefone de Contacto',
                'requisitos': 'Requisitos',
                'beneficios': 'Benefícios',
                'tarefas': 'Tarefas',
                'experiencia_necessaria': 'Experiência Necessária',
                'publico_alvo': 'Público-Alvo',
                'destinatario': 'Destinado a',
                'objetivos': 'Objetivos',
                'website': 'Website',
                'imagem_url': 'Imagem',
                'evento_pago': 'Evento Pago',
                'preco': 'Preço',
                'itens_precisos': 'Itens Necessários',
                'como_doar': 'Como Doar',
                'horario_recepcao': 'Horário de Receção',
                'status': 'Estado',
                'mensagem_admin': 'Mensagem do Admin',
                'data_criacao': 'Data de Criação',
                'idade_minima': 'Idade Mínima',
                'pontos_voluntariado': 'Pontos de Voluntariado'
            };

            let html = '<div style="display: grid; gap: 0;">';

            // Status badge no topo
            const statusBadge = getConteudoStatusBadge(c.status);
            html += `<div style="padding: 12px 16px; background: var(--bg-light); border-bottom: 1px solid var(--border-color); display: flex; align-items: center; gap: 10px;">
                <span style="font-size: 11px; background: white; padding: 3px 10px; border-radius: 4px; font-weight: 600; border: 1px solid var(--border-color);">${tipoLabel}</span>
                ${statusBadge}
            </div>`;

            // Imagem se existir
            if (c.imagem_url) {
                const imgSrc = c.imagem_url.startsWith('http') ? c.imagem_url : API_URL.replace('/admin', '') + '/' + c.imagem_url;
                html += `<div style="padding: 16px; text-align: center; border-bottom: 1px solid var(--border-color);">
                    <img src="${imgSrc}" alt="${c.nome}" style="max-width: 100%; max-height: 250px; border-radius: 8px; object-fit: cover;"
                         onerror="this.style.display='none'">
                </div>`;
            }

            // Campos do conteúdo
            for (const [key, value] of Object.entries(c)) {
                if (hiddenFields.includes(key)) continue;
                if (value === null || value === '' || value === undefined) continue;
                if (key === 'imagem_url') continue; // já mostrado acima

                const label = fieldLabels[key] || key.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase());
                let displayValue = value;

                // Formatações especiais
                if (key === 'status') {
                    continue; // já mostrado no badge
                } else if (key === 'hora' && typeof value === 'string' && value.split(':').length === 3) {
                    // Remover segundos da hora (11:30:00 -> 11:30)
                    const parts = value.split(':');
                    displayValue = parts[0] + ':' + parts[1];
                } else if (key === 'data_criacao') {
                    displayValue = formatDate(value);
                } else if (key === 'evento_pago') {
                    displayValue = value == 1 ? 'Sim' : 'Não';
                } else if (key === 'preco' && value) {
                    displayValue = parseFloat(value).toFixed(2) + ' €';
                } else if (key === 'website') {
                    displayValue = `<a href="${value}" target="_blank" style="color: var(--primary-green); text-decoration: underline;">${value}</a>`;
                } else if (key === 'mensagem_admin') {
                    displayValue = `<span style="color: #C62828;">${value}</span>`;
                }

                // Campos longos (descrição, objetivos, etc.)
                const isLongField = ['descricao', 'objetivos', 'tarefas', 'requisitos', 'beneficios', 'itens_precisos', 'como_doar'].includes(key);

                html += `<div style="padding: 10px 16px; border-bottom: 1px solid #f0f0f0; ${isLongField ? '' : 'display: flex; justify-content: space-between; align-items: start;'}">
                    <span style="font-size: 12px; font-weight: 600; color: var(--text-gray); ${isLongField ? 'display: block; margin-bottom: 6px;' : 'min-width: 160px;'}">${label}</span>
                    <span style="font-size: 13px; ${isLongField ? 'white-space: pre-wrap; line-height: 1.5;' : 'text-align: right; flex: 1;'}">${displayValue}</span>
                </div>`;
            }

            html += '</div>';

            document.getElementById('conteudo-detalhes-body').innerHTML = html;

            // Carregar alterações recentes se existirem
            loadConteudoAlteracoes(c.id, c.tipo_conteudo);

            // Botões de ação no rodapé se pendente
            let actionsHtml = '';
            if (c.status === 'pendente') {
                const safeNome = (c.nome || '').replace(/'/g, "\\'");
                actionsHtml = `
                    <button class="btn btn-secondary" onclick="closeModal('modal-conteudo-detalhes')">Fechar</button>
                    <button class="btn" style="background: var(--error); color: white;" onclick="closeModal('modal-conteudo-detalhes'); openConteudoAcao(${c.id}, '${c.tipo_conteudo}', '${safeNome}', 'rejeitar')">Rejeitar</button>
                    <button class="btn btn-primary" onclick="closeModal('modal-conteudo-detalhes'); openConteudoAcao(${c.id}, '${c.tipo_conteudo}', '${safeNome}', 'aprovar')">Aprovar</button>
                `;
            } else {
                actionsHtml = `<button class="btn btn-secondary" onclick="closeModal('modal-conteudo-detalhes')">Fechar</button>`;
            }
            document.getElementById('conteudo-detalhes-actions').innerHTML = actionsHtml;

            openModal('modal-conteudo-detalhes');
        }

        async function loadConteudoAlteracoes(conteudoId, tipoConteudo) {
            try {
                const response = await authFetch(`${API_URL}/admin_conteudo_alteracoes.php?conteudo_id=${conteudoId}&tipo_conteudo=${tipoConteudo}`);
                const result = await response.json();
                if (result.success && result.data && result.data.length > 0) {
                    let altHtml = `<div style="padding: 16px; border-top: 2px solid #FF9800; background: #FFF8E1;">
                        <h4 style="margin: 0 0 12px; color: #E65100; font-size: 14px;">
                            <span style="margin-right: 6px;">&#9888;</span> Últimas Alterações
                        </h4>`;

                    result.data.forEach(entry => {
                        altHtml += `<div style="margin-bottom: 12px; padding: 10px; background: white; border-radius: 8px; border: 1px solid #ffe0b2;">
                            <small style="color: gray;">${formatDate(entry.criado_em)}</small>
                            <table style="width: 100%; border-collapse: collapse; margin-top: 6px; font-size: 13px;">
                                <tr style="background: #f5f5f5;">
                                    <th style="padding: 4px 8px; text-align: left; font-size: 11px; color: #666;">Campo</th>
                                    <th style="padding: 4px 8px; text-align: left; font-size: 11px; color: #c62828;">Antes</th>
                                    <th style="padding: 4px 8px; text-align: left; font-size: 11px; color: #2E7D32;">Depois</th>
                                </tr>`;
                        const alteracoes = typeof entry.alteracoes === 'string' ? JSON.parse(entry.alteracoes) : entry.alteracoes;
                        alteracoes.forEach(a => {
                            altHtml += `<tr style="border-bottom: 1px solid #f0f0f0;">
                                <td style="padding: 4px 8px; font-weight: 600; color: #555;">${a.campo}</td>
                                <td style="padding: 4px 8px; color: #c62828; text-decoration: line-through; max-width: 200px; overflow: hidden; text-overflow: ellipsis;">${a.antigo || '—'}</td>
                                <td style="padding: 4px 8px; color: #2E7D32; font-weight: 500; max-width: 200px; overflow: hidden; text-overflow: ellipsis;">${a.novo || '—'}</td>
                            </tr>`;
                        });
                        altHtml += '</table></div>';
                    });

                    altHtml += '</div>';
                    document.getElementById('conteudo-detalhes-body').innerHTML += altHtml;
                }
            } catch (e) {
                console.log('Erro ao carregar alterações:', e);
            }
        }

        // Event listeners para pesquisa de instituições
        document.getElementById('search-instituicoes').addEventListener('keyup', function(e) {
            if (e.key === 'Enter') loadInstituicoes();
        });

        document.getElementById('filter-instituicao-status').addEventListener('change', function() {
            loadInstituicoes();
        });


        // ========== SUGESTÕES ==========
        let currentSugestaoId = null;

        async function loadSugestoes(page = 1) {
            const tipo = document.getElementById('filter-sug-tipo').value;

            let url = `${API_URL}/admin_sugestoes.php?id_admin=${ADMIN_ID}&page=${page}&limit=15`;
            if (tipo) url += `&tipo=${tipo}`;

            try {
                const response = await authFetch(url);
                const result   = await response.json();

                if (result.success && result.data) {
                    const { sugestoes, pagination } = result.data;

                    renderSugestoesTable(sugestoes, pagination);
                } else {
                    document.getElementById('sugestoes-table').innerHTML =
                        `<div class="error-message"><strong><i class="fas fa-times-circle" style="margin-right:6px;"></i>Erro</strong><br>${result.message || 'Erro ao carregar'}</div>`;
                }
            } catch (e) {
                document.getElementById('sugestoes-table').innerHTML =
                    `<div class="error-message"><strong><i class="fas fa-times-circle" style="margin-right:6px;"></i>Erro de conexão</strong><br>${e.message}</div>`;
            }
        }

        function renderSugestoesTable(sugestoes, pagination) {
            let html = sugestoes.length > 0 ? `
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Utilizador</th>
                            <th>Email</th>
                            <th>Tipo</th>
                            <th>Nome</th>
                            <th>Data</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${sugestoes.map(s => `
                            <tr>
                                <td>${s.id}</td>
                                <td>${s.nome_utilizador || '—'}</td>
                                <td>${s.email_utilizador || '—'}</td>
                                <td><span class="badge badge-primary">${s.tipo}</span></td>
                                <td>${s.nome}</td>
                                <td>${formatDate(s.criado_em)}</td>
                                <td>
                                    <button class="btn btn-view" onclick="verSugestao(${s.id})">Ver Detalhes</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            ` : '<p class="empty-message">Nenhuma sugestão encontrada</p>';

            html += renderPagination(pagination ? {
                current_page: pagination.page,
                total_pages:  pagination.total_pages,
                total_items:  pagination.total,
                per_page:     pagination.limit,
            } : null, 'sugestoes');

            document.getElementById('sugestoes-table').innerHTML = html;
        }

        let allSugestoes = [];

        function downloadCurrentSugestaoImage() {
            const s = allSugestoes.find(x => x.id == currentSugestaoId);
            if (!s || !s.imagem_url) return;

            const baseApiUrl = API_URL.replace('/admin', '');
            const imgSrc = s.imagem_url.startsWith('http')
                ? s.imagem_url
                : `${baseApiUrl}/${s.imagem_url}`;

            // Extrair caminho relativo pelo marcador /conecta_te_api/
            // (funciona independentemente do dominio guardado na BD)
            const marcador = '/conecta_te_api/';
            const idx = imgSrc.indexOf(marcador);
            const caminho = idx !== -1 ? imgSrc.slice(idx + marcador.length) : null;

            if (caminho && caminho.startsWith('uploads/')) {
                const downloadUrl = `${baseApiUrl}/download_imagem.php?caminho=${encodeURIComponent(caminho)}`;
                const a = document.createElement('a');
                a.href = downloadUrl;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
            } else {
                window.open(imgSrc, '_blank');
            }
        }

        async function deleteSugestao() {
            if (!currentSugestaoId) return;
            if (!confirm('Tem a certeza que quer apagar esta sugestão? Esta ação não pode ser desfeita.')) return;
            try {
                const response = await authFetch(`${API_URL}/admin_sugestoes.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id_admin: ADMIN_ID, id: currentSugestaoId }),
                });
                const result = await response.json();
                if (result.success) {
                    closeModal('modal-sugestao');
                    showTabAlert('sugestoes-alert', 'Sugestão apagada com sucesso.', 'success');
                    loadSugestoes();
                } else {
                    showTabAlert('sugestoes-alert', 'Erro: ' + result.message, 'error');
                }
            } catch (e) {
                showTabAlert('sugestoes-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }

        async function verSugestao(id) {
            // Buscar da lista carregada ou recarregar
            const url = `${API_URL}/admin_sugestoes.php?id_admin=${ADMIN_ID}&limit=100`;
            try {
                const response = await authFetch(url);
                const result   = await response.json();
                if (!result.success) return;
                allSugestoes = result.data.sugestoes || [];
            } catch (e) { return; }

            const s = allSugestoes.find(x => x.id == id);
            if (!s) return;

            currentSugestaoId = id;

            const imgSrc = s.imagem_url
                ? (s.imagem_url.startsWith('http') ? s.imagem_url : `${API_URL.replace('/admin', '')}/${s.imagem_url}`)
                : null;

            document.getElementById('sugestao-content').innerHTML = `
                <div style="display: grid; gap: 12px;">
                    ${imgSrc ? `
                        <div style="background:#f5f5f5;border-radius:8px;text-align:center;">
                            <img src="${imgSrc}" alt="${s.nome}" style="max-width:100%;max-height:260px;object-fit:contain;border-radius:8px;" onerror="this.parentElement.style.display='none'">
                        </div>
                    ` : ''}
                    <div style="display:flex;justify-content:flex-end;gap:8px;">
                        ${imgSrc ? `<button class="btn btn-view" onclick="downloadCurrentSugestaoImage()">Descarregar Foto</button>` : ''}
                        <button class="btn btn-danger" onclick="deleteSugestao()">Apagar</button>
                    </div>
                    <div style="display: flex; gap: 8px; align-items: center;">
                        <span style="background: var(--bg-light); border: 1px solid var(--border-color); border-radius: 6px; padding: 3px 10px; font-size: 12px; font-weight: 600;">${s.tipo}</span>
                        <strong style="font-size: 18px;">${s.nome}</strong>
                    </div>
                    <div><strong>Utilizador:</strong> ${s.nome_utilizador || '—'} (${s.email_utilizador || '—'})</div>
                    <div><strong>Descrição:</strong><br><span style="color: var(--text-gray);">${s.descricao}</span></div>
                    ${s.localizacao ? `<div><strong>Localização:</strong> ${s.localizacao}</div>` : ''}
                    ${s.website ? `<div><strong>Website:</strong> <a href="${s.website}" target="_blank" style="color: var(--primary-green);">${s.website}</a></div>` : ''}
                    <div><strong>Submetido em:</strong> ${formatDate(s.criado_em)}</div>
                    ${s.notas_admin ? `<div style="background: #fff3e0; border-left: 3px solid #FF9800; padding: 10px; border-radius: 4px;"><strong>Notas admin:</strong> ${s.notas_admin}</div>` : ''}
                </div>
            `;

            openModal('modal-sugestao');
        }

        async function updateSugestao(estado) {
            if (!currentSugestaoId) return;
            const notas = document.getElementById('sug-notas')?.value || null;

            try {
                const response = await authFetch(`${API_URL}/admin_sugestoes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id_admin: ADMIN_ID, id: currentSugestaoId, estado, notas_admin: notas }),
                });
                const result = await response.json();
                if (result.success) {
                    closeModal('modal-sugestao');
                    showTabAlert('sugestoes-alert', 'Sugestão atualizada com sucesso.', 'success');
                    loadSugestoes();
                } else {
                    showTabAlert('sugestoes-alert', 'Erro: ' + result.message, 'error');
                }
            } catch (e) {
                showTabAlert('sugestoes-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }

        // ============================================
        // REPORTES
        // ============================================

        let currentReporteId = null;

        async function loadReportes(page = 1) {
            const tipo   = document.getElementById('filter-rep-tipo').value;
            const estado = document.getElementById('filter-rep-estado').value;

            let url = `${API_URL}/admin_reportes.php?page=${page}&limit=15`;
            if (tipo)   url += `&tipo=${tipo}`;
            if (estado) url += `&estado=${estado}`;

            try {
                const response = await authFetch(url);
                const result   = await response.json();

                if (result.success && result.data) {
                    const { reportes, pagination, estatisticas } = result.data;
                    renderReportesStats(estatisticas);
                    renderReportesTable(reportes, pagination);
                } else {
                    document.getElementById('reportes-table').innerHTML =
                        `<div class="error-message"><strong><i class="fas fa-times-circle" style="margin-right:6px;"></i>Erro</strong><br>${result.message || 'Erro ao carregar'}</div>`;
                }
            } catch (e) {
                document.getElementById('reportes-table').innerHTML =
                    `<div class="error-message"><strong><i class="fas fa-times-circle" style="margin-right:6px;"></i>Erro de conexão</strong><br>${e.message}</div>`;
            }
        }

        function renderReportesStats(stats) {
            if (!stats) return;
            document.getElementById('rep-stat-pendentes').textContent = (stats.pendente || 0) + (stats.em_analise || 0) + (stats.rejeitado || 0);
            document.getElementById('rep-stat-resolvidos').textContent = stats.resolvido || 0;
        }

        function getReporteBadge(estado) {
            if (estado === 'resolvido') {
                return '<span class="badge badge-success">Resolvido</span>';
            }
            return '<span class="badge badge-warning">Pendente</span>';
        }

        function renderReportesTable(reportes, pagination) {
            let html = reportes.length > 0 ? `
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Reportado por</th>
                            <th>Origem</th>
                            <th>Tipo</th>
                            <th>Estado</th>
                            <th>Data</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${reportes.map(r => {
                            const isInst = r.origem === 'instituicao';
                            const nome = isInst ? (r.nome_instituicao || '—') : (r.nome_utilizador || '—');
                            const email = isInst ? (r.email_instituicao || '') : (r.email_utilizador || '');
                            const origemBadge = isInst
                                ? '<span class="badge" style="background: #F3E5F5; color: #7B1FA2;">Instituição</span>'
                                : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Utilizador</span>';
                            return `
                            <tr>
                                <td>${r.id}</td>
                                <td>${nome}<br><small style="color:gray;">${email}</small></td>
                                <td>${origemBadge}</td>
                                <td><span class="badge" style="background: #E3F2FD; color: #1565C0;">${r.tipo.replace('_', ' ')}</span>${r.imagem_url ? ' <i class="fas fa-image" style="color:#1565C0;margin-left:4px;" title="Com imagem"></i>' : ''}</td>
                                <td>${getReporteBadge(r.estado)}</td>
                                <td>${formatDate(r.criado_em)}</td>
                                <td>
                                    <button class="btn btn-view" onclick="verReporte(${r.id})">Ver Detalhes</button>
                                </td>
                            </tr>
                        `}).join('')}
                    </tbody>
                </table>
            ` : '<p class="empty-message">Nenhum reporte encontrado</p>';

            html += renderPagination(pagination ? {
                current_page: pagination.page,
                total_pages:  pagination.total_pages,
                total_items:  pagination.total,
                per_page:     pagination.limit,
            } : null, 'reportes');

            document.getElementById('reportes-table').innerHTML = html;
        }

        let allReportes = [];

        async function verReporte(id) {
            const url = `${API_URL}/admin_reportes.php?limit=100`;
            try {
                const response = await authFetch(url);
                const result   = await response.json();
                if (!result.success) return;
                allReportes = result.data.reportes || [];
            } catch (e) { return; }

            const r = allReportes.find(x => x.id == id);
            if (!r) return;

            currentReporteId = id;

            document.getElementById('reporte-content').innerHTML = `
                <div style="display: grid; gap: 12px;">
                    <div style="display: flex; gap: 8px; align-items: center;">
                        ${getReporteBadge(r.estado)}
                        <span class="badge" style="background: #E3F2FD; color: #1565C0;">${r.tipo.replace('_', ' ')}</span>
                    </div>
                    <div><strong>Reportado por:</strong> ${r.origem === 'instituicao' ? (r.nome_instituicao || '—') : (r.nome_utilizador || '—')} (${r.origem === 'instituicao' ? (r.email_instituicao || '—') : (r.email_utilizador || '—')})</div>
                    <div><strong>Origem:</strong> ${r.origem === 'instituicao' ? '<span class="badge" style="background: #F3E5F5; color: #7B1FA2;">Instituição</span>' : '<span class="badge" style="background: #E8F5E9; color: #2E7D32;">Utilizador</span>'}</div>
                    <div><strong>Descrição:</strong><br><span style="color: var(--text-gray);">${r.descricao}</span></div>
                    ${r.imagem_url ? `<div><strong>Imagem anexada:</strong><br><img src="${r.imagem_url}" alt="Imagem do reporte" style="max-width:100%;max-height:300px;border-radius:8px;margin-top:6px;cursor:pointer;border:1px solid #ddd;" onclick="window.open('${r.imagem_url}','_blank')"></div>` : ''}
                    ${r.tipo_conteudo ? `<div><strong>Tipo de conteúdo:</strong> ${r.tipo_conteudo}</div>` : ''}
                    ${r.id_conteudo ? `<div><strong>ID do conteúdo:</strong> ${r.id_conteudo}</div>` : ''}
                    <div><strong>Submetido em:</strong> ${formatDate(r.criado_em)}</div>
                    ${r.notas_admin ? `<div style="background: #fff3e0; border-left: 3px solid #FF9800; padding: 10px; border-radius: 4px;"><strong>Notas admin:</strong> ${r.notas_admin}</div>` : ''}

                    <div style="margin-top: 12px;">
                        <label style="font-weight:600;display:block;margin-bottom:4px;">Notas do admin:</label>
                        <textarea id="rep-notas" rows="3" style="width:100%;padding:8px;border:1px solid #ddd;border-radius:6px;" placeholder="Adicionar notas...">${r.notas_admin || ''}</textarea>
                    </div>

                    <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px;">
                        <button class="btn btn-success" onclick="updateReporte('resolvido')">Marcar como Resolvido</button>
                        <button class="btn" style="background:#dc3545;color:white;margin-left:auto;" onclick="deleteReporte()">Apagar</button>
                    </div>
                </div>
            `;

            openModal('modal-reporte');
        }

        async function updateReporte(estado) {
            if (!currentReporteId) return;
            const notas = document.getElementById('rep-notas')?.value || null;

            try {
                const response = await authFetch(`${API_URL}/admin_reportes.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id: currentReporteId, estado, notas_admin: notas }),
                });
                const result = await response.json();
                if (result.success) {
                    closeModal('modal-reporte');
                    showTabAlert('reportes-alert', 'Reporte atualizado com sucesso.', 'success');
                    loadReportes();
                } else {
                    showTabAlert('reportes-alert', 'Erro: ' + result.message, 'error');
                }
            } catch (e) {
                showTabAlert('reportes-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }

        async function deleteReporte() {
            if (!currentReporteId) return;
            if (!confirm('Tem a certeza que quer apagar este reporte?')) return;
            try {
                const response = await authFetch(`${API_URL}/admin_reportes.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id: currentReporteId }),
                });
                const result = await response.json();
                if (result.success) {
                    closeModal('modal-reporte');
                    showTabAlert('reportes-alert', 'Reporte apagado com sucesso.', 'success');
                    loadReportes();
                } else {
                    showTabAlert('reportes-alert', 'Erro: ' + result.message, 'error');
                }
            } catch (e) {
                showTabAlert('reportes-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }


        // ════════════════════════════════════════
        // RECOMPENSAS
        // ════════════════════════════════════════
        let _recompensasCache = [];

        function editarRecompensaById(id) {
            const r = _recompensasCache.find(x => x.id == id);
            if (r) editarRecompensa(r);
        }

        async function loadRecompensas() {
            const search    = document.getElementById('search-recompensas').value;
            const categoria = document.getElementById('filter-rec-categoria').value;
            let url = `${API_URL}/admin_recompensas.php?1=1`;
            if (search)    url += `&search=${encodeURIComponent(search)}`;
            if (categoria) url += `&categoria=${encodeURIComponent(categoria)}`;

            document.getElementById('recompensas-table').innerHTML = '<div class="loading"><div class="loading-spinner"></div>A carregar...</div>';
            try {
                const r = await authFetch(url);
                const d = await r.json();
                if (!d.success) { showTabAlert('recompensas-alert', d.message, 'error'); return; }

                const est = d.data.estatisticas || {};
                document.getElementById('rec-stat-total').textContent       = est.total ?? 0;
                document.getElementById('rec-stat-disponiveis').textContent = est.disponiveis ?? 0;
                document.getElementById('rec-stat-resgates').textContent    = est.total_resgates ?? 0;
                document.getElementById('rec-stat-pontos').textContent      = `${est.min_pontos ?? '—'} / ${est.max_pontos ?? '—'}`;

                const items = d.data.recompensas || [];
                _recompensasCache = items;
                if (items.length === 0) {
                    document.getElementById('recompensas-table').innerHTML = '<p class="empty-message">Nenhuma recompensa encontrada.</p>';
                    return;
                }
                let html = `<table class="table">
                    <thead>
                        <tr>
                            <th>Nome</th>
                            <th>Categoria</th>
                            <th>Pontos</th>
                            <th>Resgates</th>
                            <th>Disponível</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>`;
                items.forEach(r => {
                    html += `<tr>
                        <td>${r.nome}</td>
                        <td><span class="badge badge-success">${r.categoria}</span></td>
                        <td><strong>${r.pontos_necessarios}</strong></td>
                        <td>${r.total_resgates ?? 0}</td>
                        <td>${r.disponivel ? '<span class="badge badge-success">Sim</span>' : '<span class="badge badge-danger">Não</span>'}</td>
                        <td>
                            <div class="action-buttons">
                                <button class="btn-icon btn-edit" onclick="editarRecompensaById(${r.id})" title="Editar"><i class="fas fa-edit"></i></button>
                                <button class="btn-icon btn-delete" data-nome="${r.nome.replace(/"/g,'&quot;')}" onclick="apagarRecompensa(${r.id},this.dataset.nome)" title="Apagar"><i class="fas fa-trash"></i></button>
                            </div>
                        </td>
                    </tr>`;
                });
                html += '</tbody></table>';
                document.getElementById('recompensas-table').innerHTML = html;
            } catch (e) {
                showTabAlert('recompensas-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }

        function abrirCriarRecompensa() {
            document.getElementById('rec-modal-title').textContent = 'Nova Recompensa';
            document.getElementById('rec-id').value        = '';
            document.getElementById('rec-nome').value      = '';
            document.getElementById('rec-descricao').value = '';
            document.getElementById('rec-pontos').value    = '';
            document.getElementById('rec-categoria').value = 'Produtos';
            document.getElementById('rec-disponivel').checked = true;
            document.getElementById('rec-imagem').value   = '';
            openModal('modal-criar-recompensa');
        }

        function editarRecompensa(r) {
            document.getElementById('rec-modal-title').textContent = 'Editar Recompensa';
            document.getElementById('rec-id').value        = r.id;
            document.getElementById('rec-nome').value      = r.nome;
            document.getElementById('rec-descricao').value = r.descricao || '';
            document.getElementById('rec-pontos').value    = r.pontos_necessarios;
            document.getElementById('rec-categoria').value = r.categoria;
            document.getElementById('rec-disponivel').checked = !!r.disponivel;
            document.getElementById('rec-imagem').value   = r.imagem_url || '';
            openModal('modal-criar-recompensa');
        }

        async function salvarRecompensa() {
            const id        = document.getElementById('rec-id').value;
            const nome      = document.getElementById('rec-nome').value.trim();
            const descricao = document.getElementById('rec-descricao').value.trim();
            const pontos    = parseInt(document.getElementById('rec-pontos').value);
            const categoria = document.getElementById('rec-categoria').value;
            const disponivel= document.getElementById('rec-disponivel').checked;
            const imagem    = document.getElementById('rec-imagem').value.trim();

            if (!nome || !pontos || !categoria) { alert('Preencha os campos obrigatórios.'); return; }

            const payload = { nome, descricao, pontos_necessarios: pontos, categoria, disponivel, imagem_url: imagem || null };
            const method  = id ? 'PUT' : 'POST';
            if (id) payload.id = parseInt(id);

            try {
                const r = await authFetch(`${API_URL}/admin_recompensas.php`, {
                    method,
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(payload),
                });
                const d = await r.json();
                if (d.success) {
                    closeModal('modal-criar-recompensa');
                    showTabAlert('recompensas-alert', d.message, 'success');
                    loadRecompensas();
                } else {
                    alert('Erro: ' + d.message);
                }
            } catch (e) { alert('Erro: ' + e.message); }
        }

        async function apagarRecompensa(id, nome) {
            if (!confirm(`Apagar a recompensa "${nome}"? Esta ação é irreversível.`)) return;
            try {
                const r = await authFetch(`${API_URL}/admin_recompensas.php`, {
                    method: 'DELETE',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id }),
                });
                const d = await r.json();
                if (d.success) {
                    showTabAlert('recompensas-alert', d.message, 'success');
                    loadRecompensas();
                } else {
                    showTabAlert('recompensas-alert', 'Erro: ' + d.message, 'error');
                }
            } catch (e) { showTabAlert('recompensas-alert', 'Erro: ' + e.message, 'error'); }
        }

        // ════════════════════════════════════════
        // RESGATES
        // ════════════════════════════════════════
        async function loadResgates() {
            const estado = document.getElementById('filter-res-estado').value;
            let url = `${API_URL}/admin_resgates.php?1=1`;
            if (estado) url += `&estado=${estado}`;

            document.getElementById('resgates-table').innerHTML = '<div class="loading"><div class="loading-spinner"></div>A carregar...</div>';
            try {
                const r = await authFetch(url);
                const d = await r.json();
                if (!d.success) { showTabAlert('resgates-alert', d.message, 'error'); return; }

                const est = d.data.estatisticas || {};
                document.getElementById('res-stat-total').textContent     = est.total ?? 0;
                document.getElementById('res-stat-pendentes').textContent = est.pendentes ?? 0;
                document.getElementById('res-stat-entregues').textContent = est.entregues ?? 0;

                const items = d.data.resgates || [];
                if (items.length === 0) {
                    document.getElementById('resgates-table').innerHTML = '<p class="empty-message">Nenhum resgate encontrado.</p>';
                    return;
                }
                let html = `<table class="table">
                    <thead>
                        <tr>
                            <th>Utilizador</th>
                            <th>Recompensa</th>
                            <th>Pontos</th>
                            <th>Data</th>
                            <th>Estado</th>
                            <th>Ação</th>
                        </tr>
                    </thead>
                    <tbody>`;
                items.forEach(r => {
                    const isPendente = r.estado === 'pendente';
                    html += `<tr>
                        <td>
                            <strong>${r.utilizador_nome}</strong><br>
                            <small>${r.utilizador_email}</small>
                        </td>
                        <td>
                            ${r.recompensa_nome}<br>
                            <small><span class="badge badge-info">${r.recompensa_categoria}</span></small>
                        </td>
                        <td><strong>${r.pontos_necessarios}</strong></td>
                        <td>${r.data_resgate_fmt}</td>
                        <td>${isPendente ? '<span class="badge badge-warning">Pendente</span>' : '<span class="badge badge-success">Entregue</span>'}</td>
                        <td>
                            <div class="action-buttons">
                                ${isPendente
                                    ? `<button class="btn-icon btn-edit" onclick="marcarResgate(${r.id},'entregue')" title="Marcar Entregue"><i class="fas fa-check"></i></button>`
                                    : `<button class="btn-icon" style="background:#E3F2FD;color:#1565C0;" onclick="marcarResgate(${r.id},'pendente')" title="Reverter para Pendente"><i class="fas fa-undo"></i></button>`
                                }
                            </div>
                        </td>
                    </tr>`;
                });
                html += '</tbody></table>';
                document.getElementById('resgates-table').innerHTML = html;
            } catch (e) {
                showTabAlert('resgates-alert', 'Erro de conexão: ' + e.message, 'error');
            }
        }

        async function marcarResgate(id, estado) {
            const label = estado === 'entregue' ? 'marcar como entregue' : 'reverter para pendente';
            if (!confirm(`Tem a certeza que quer ${label} este resgate?`)) return;
            try {
                const r = await authFetch(`${API_URL}/admin_resgates.php`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ id, estado }),
                });
                const d = await r.json();
                if (d.success) {
                    showTabAlert('resgates-alert', d.message, 'success');
                    loadResgates();
                } else {
                    showTabAlert('resgates-alert', 'Erro: ' + d.message, 'error');
                }
            } catch (e) { showTabAlert('resgates-alert', 'Erro: ' + e.message, 'error'); }
        }


    </script>
</body>
</html>