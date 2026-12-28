<?php
/**
 * ========================================
 * CONECTA-TE - Lembrete Semanal (Cron Job)
 * ========================================
 *
 * Envia lembrete automático para Ajudantes e Híbridos
 * Executar no Domingo (final da semana)
 *
 * Windows Task Scheduler:
 *   php C:\xampp\htdocs\conecta_te_api\cron_weekly_reminder.php
 *
 * URL (com chave):
 *   http://localhost/conecta_te_api/cron_weekly_reminder.php?key=VALOR_DE_CRON_KEY
 */

// Define CRON_KEY (ver config.local.example.php)
require_once __DIR__ . '/config.local.php';

$isCliMode = php_sapi_name() === 'cli';
$hasSecretKey = isset($_GET['key']) && is_string($_GET['key'])
    && hash_equals(CRON_KEY, $_GET['key']);

if (!$isCliMode && !$hasSecretKey) {
    http_response_code(403);
    die("Acesso negado");
}

require_once __DIR__ . '/notification_helper.php';

$timestamp = date('Y-m-d H:i:s');

// Enviar lembrete semanal para Ajudantes e Híbridos
notifyWeeklyReminder();

// Log
$logMsg = "[$timestamp] Lembrete semanal enviado para Ajudantes e Hibridos\n";
error_log($logMsg, 3, __DIR__ . '/logs/cron_reminder.log');

if ($isCliMode) {
    echo $logMsg;
} else {
    header('Content-Type: application/json');
    echo json_encode([
        'success' => true,
        'message' => 'Lembrete semanal enviado',
        'timestamp' => $timestamp
    ]);
}
?>
