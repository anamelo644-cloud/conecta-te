<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Conecta-te API - Dashboard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            max-width: 900px;
            width: 100%;
            padding: 50px;
        }

        .header {
            text-align: center;
            margin-bottom: 50px;
        }

        .header h1 {
            color: #667eea;
            font-size: 42px;
            margin-bottom: 10px;
        }

        .header p {
            color: #666;
            font-size: 18px;
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 25px;
            margin-bottom: 40px;
        }

        .card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 15px;
            padding: 30px;
            color: white;
            text-decoration: none;
            transition: transform 0.3s, box-shadow 0.3s;
            cursor: pointer;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 40px rgba(102, 126, 234, 0.4);
        }

        .card-icon {
            font-size: 48px;
            margin-bottom: 15px;
        }

        .card h2 {
            font-size: 24px;
            margin-bottom: 10px;
        }

        .card p {
            font-size: 14px;
            opacity: 0.9;
        }

        .endpoints {
            background: #f8f9fa;
            border-radius: 15px;
            padding: 30px;
        }

        .endpoints h3 {
            color: #333;
            margin-bottom: 20px;
            font-size: 22px;
        }

        .endpoint-item {
            background: white;
            border-left: 4px solid #667eea;
            padding: 15px 20px;
            margin-bottom: 15px;
            border-radius: 8px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .endpoint-item .method {
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 5px;
            font-weight: bold;
            font-size: 12px;
        }

        .endpoint-item .path {
            flex: 1;
            margin: 0 20px;
            color: #333;
            font-family: 'Courier New', monospace;
        }

        .endpoint-item .test-btn {
            background: #28a745;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }

        .endpoint-item .test-btn:hover {
            background: #218838;
        }

        .footer {
            text-align: center;
            margin-top: 40px;
            color: #999;
            font-size: 14px;
        }

        @media (max-width: 768px) {
            .container {
                padding: 30px 20px;
            }

            .header h1 {
                font-size: 32px;
            }

            .endpoint-item {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
            }

            .endpoint-item .path {
                margin: 10px 0;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🌟 Conecta-te</h1>
            <p>Sistema de Gestão e API REST</p>
        </div>

        <div class="cards">
            <a href="/conecta_te_api/admin/admin_login.php" class="card">
                <div class="card-icon">👨‍💼</div>
                <h2>Painel Admin</h2>
                <p>Gerir eventos, utilizadores e conteúdos da plataforma</p>
            </a>

            <a href="#" class="card" onclick="alert('Abre a app Conecta-te no teu dispositivo!'); return false;">
                <div class="card-icon">📱</div>
                <h2>App Mobile</h2>
                <p>Aceder à aplicação Flutter no dispositivo</p>
            </a>

            <a href="https://github.com" class="card" target="_blank">
                <div class="card-icon">📚</div>
                <h2>Documentação</h2>
                <p>Ver documentação completa da API</p>
            </a>
        </div>

        <div class="endpoints">
            <h3>🔌 Endpoints Disponíveis</h3>
            
            <div class="endpoint-item">
                <span class="method">GET</span>
                <span class="path">/eventos_scraper.php</span>
                <button class="test-btn" onclick="testar('eventos_scraper.php')">Testar</button>
            </div>

            <div class="endpoint-item">
                <span class="method">POST</span>
                <span class="path">/login.php</span>
                <button class="test-btn" onclick="alert('Usa Postman ou Thunder Client para testar endpoints POST')">Info</button>
            </div>

            <div class="endpoint-item">
                <span class="method">POST</span>
                <span class="path">/register.php</span>
                <button class="test-btn" onclick="alert('Usa Postman ou Thunder Client para testar endpoints POST')">Info</button>
            </div>

            <div class="endpoint-item">
                <span class="method">GET</span>
                <span class="path">/get_projetos.php</span>
                <button class="test-btn" onclick="testar('get_projetos.php')">Testar</button>
            </div>

            <div class="endpoint-item">
                <span class="method">GET</span>
                <span class="path">/get_voluntariados.php</span>
                <button class="test-btn" onclick="testar('get_voluntariados.php')">Testar</button>
            </div>

            <div class="endpoint-item">
                <span class="method">GET</span>
                <span class="path">/get_recompensas.php</span>
                <button class="test-btn" onclick="testar('get_recompensas.php')">Testar</button>
            </div>
        </div>

        <div class="footer">
            <p>Conecta-te API © 2025 - Projeto de Aptidão Profissional</p>
        </div>
    </div>

    <script>
        function testar(endpoint) {
            const baseUrl = window.location.origin + '/conecta_te_api/';
            window.open(baseUrl + endpoint, '_blank');
        }
    </script>
</body>
</html>