<?php
/**
 * ========================================
 * CONECTA-TE ADMIN - Logout
 * ========================================
 * Terminar sessão de administrador
 */

session_start();

// Log da atividade antes de destruir a sessão
if (isset($_SESSION['admin_id'])) {
    require_once 'admin_config.php';
    
    logActivity("ADMIN_LOGOUT", [
        'admin_id' => $_SESSION['admin_id'],
        'email' => $_SESSION['admin_email'] ?? 'desconhecido',
        'ip' => $_SERVER['REMOTE_ADDR'] ?? 'desconhecido'
    ]);
    
    $conn->close();
}

// Destruir todas as variáveis de sessão
$_SESSION = array();

// Destruir o cookie de sessão
if (isset($_COOKIE[session_name()])) {
    setcookie(session_name(), '', time() - 42000, '/');
}

// Destruir a sessão
session_destroy();

// Redirecionar para login
header('Location: admin_login.php');
exit();
?>