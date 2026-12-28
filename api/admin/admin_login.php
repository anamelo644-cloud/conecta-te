<?php
// Sessão dura 7 dias (604800 segundos)
$lifetime = 604800;
session_set_cookie_params($lifetime);
ini_set('session.gc_maxlifetime', $lifetime);
session_start();
setcookie(session_name(), session_id(), time() + $lifetime, '/');

if (isset($_SESSION['admin_id'])) {
    header('Location: painel_admin.php');
    exit();
}

// Incluir apenas a config base (sem headers JSON do admin_config)
require_once __DIR__ . '/../api_config.php';
$erro = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = sanitize($_POST['email']);
    $password = $_POST['password'];
    
    $sql = "SELECT id, nome, email, password, tipo FROM utilizadores WHERE email = ? AND tipo = 'admin'";
    $stmt = $conn->prepare($sql);
    
    if ($stmt) {
        $stmt->bind_param("s", $email);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows === 1) {
            $admin = $result->fetch_assoc();
            
            if (verifyPassword($password, $admin['password'])) {
                $_SESSION['admin_id'] = $admin['id'];
                $_SESSION['admin_nome'] = $admin['nome'];
                $_SESSION['admin_email'] = $admin['email'];
                $_SESSION['admin_tipo'] = $admin['tipo'];
                
                logActivity("ADMIN_LOGIN", [
                    'admin_id' => $admin['id'],
                    'email' => $email,
                    'ip' => $_SERVER['REMOTE_ADDR'] ?? 'desconhecido'
                ]);
                
                header('Location: painel_admin.php');
                exit();
            } else {
                $erro = 'Email ou password incorretos';
            }
        } else {
            $erro = 'Email ou password incorretos';
        }
        
        $stmt->close();
    } else {
        $erro = 'Erro no sistema. Tente novamente.';
    }
}

$conn->close();

// Limpar headers JSON do api_config e definir HTML
header_remove('Content-Type');
header_remove('Access-Control-Allow-Origin');
header_remove('Access-Control-Allow-Methods');
header_remove('Access-Control-Allow-Headers');
header('Content-Type: text/html; charset=UTF-8');
?>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Conecta-te Admin - Login</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #2e7d32 0%, #43a047 50%, #66bb6a 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .login-container {
            background: white;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            width: 100%;
            max-width: 400px;
        }

        .logo {
            text-align: center;
            margin-bottom: 30px;
        }

        .logo h1 {
            color: #2e7d32;
            font-size: 28px;
            margin-bottom: 5px;
        }

        .logo p {
            color: #999;
            font-size: 14px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 500;
            font-size: 14px;
        }

        .form-group input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s;
        }

        .form-group input:focus {
            outline: none;
            border-color: #43a047;
        }

        .btn-login {
            width: 100%;
            padding: 14px;
            background: linear-gradient(135deg, #2e7d32 0%, #43a047 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }

        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(46, 125, 50, 0.4);
        }

        .btn-login:active {
            transform: translateY(0);
        }

        .erro {
            background: #fee;
            color: #c33;
            padding: 12px 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 14px;
            border-left: 4px solid #c33;
        }

        .footer {
            text-align: center;
            margin-top: 20px;
            font-size: 12px;
            color: #999;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="logo">
            <h1>Conecta-te</h1>
            <p>Painel de Administração</p>
        </div>
        
        <?php if ($erro): ?>
            <div class="erro">
                <?php echo htmlspecialchars($erro); ?>
            </div>
        <?php endif; ?>

        <!-- Campo oculto para enganar o gestor de passwords do browser -->
        <div style="display:none" aria-hidden="true">
            <input type="text" name="fake_user" tabindex="-1" autocomplete="username">
            <input type="password" name="fake_pass" tabindex="-1" autocomplete="current-password">
        </div>

        <form method="POST" action="" autocomplete="off" id="loginForm">
            <div class="form-group">
                <label for="admin_email_field">Email</label>
                <input
                    type="text"
                    id="admin_email_field"
                    name="email"
                    placeholder="Email de administrador"
                    required
                    autocomplete="off"
                    data-lpignore="true"
                    data-form-type="other"
                    value="<?php echo isset($_POST['email']) ? htmlspecialchars($_POST['email']) : ''; ?>"
                >
            </div>

            <div class="form-group">
                <label for="admin_pass_field">Password</label>
                <input
                    type="password"
                    id="admin_pass_field"
                    name="password"
                    placeholder="Palavra-passe"
                    required
                    autocomplete="off"
                    data-lpignore="true"
                    data-form-type="other"
                >
            </div>

            <button type="submit" class="btn-login">
                Entrar no Painel
            </button>
        </form>

        <div class="footer">
            Conecta-te - Painel de Administração
        </div>
    </div>

    <script>
        // Limpar campos preenchidos automaticamente pelo browser
        window.addEventListener('load', function() {
            setTimeout(function() {
                var emailField = document.getElementById('admin_email_field');
                var passField = document.getElementById('admin_pass_field');
                <?php if (!isset($_POST['email'])): ?>
                if (emailField && emailField.value) emailField.value = '';
                <?php endif; ?>
                if (passField && passField.value) passField.value = '';
            }, 100);
        });
    </script>
</body>
</html>