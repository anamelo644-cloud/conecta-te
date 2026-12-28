<?php
// Exemplo: copiar para config.local.php e preencher com os valores reais.
define('DB_HOST', 'localhost');
define('DB_USER', 'utilizador');
define('DB_PASS', 'password');
define('DB_NAME', 'conectate_pap');

// Brevo: https://app.brevo.com > SMTP & API > API Keys
define('BREVO_API_KEY', 'chave-da-brevo');

// Chave para correr cron_weekly_reminder.php pelo browser
define('CRON_KEY', 'chave-longa-e-aleatoria');
