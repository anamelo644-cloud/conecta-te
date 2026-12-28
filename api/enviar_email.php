<?php
// enviar_email.php - Enviar emails através da API da Brevo

// Define BREVO_API_KEY (ver config.local.example.php)
require_once __DIR__ . '/config.local.php';

/**
 * Envia um email usando a API da Brevo
 *
 * @param string $destinatario Email do destinatário
 * @param string $assunto Assunto do email
 * @param string $corpo HTML do corpo do email
 * @param string|null $nomeDestinatario Nome do destinatário (opcional)
 * @return bool true se enviado com sucesso
 */

function enviarEmail($destinatario, $assunto, $corpo, $nomeDestinatario = null) {
    $payload = [
        'sender'  => ['name' => 'Conecta-te', 'email' => 'conectate.suporte.pt@gmail.com'],
        'to'      => [['email' => $destinatario, 'name' => $nomeDestinatario ?? $destinatario]],
        'subject' => $assunto,
        'htmlContent' => $corpo,
        'textContent' => strip_tags(str_replace('<br>', "\n", $corpo)),
    ];

    $ch = curl_init('https://api.brevo.com/v3/smtp/email');
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST           => true,
        CURLOPT_POSTFIELDS     => json_encode($payload),
        CURLOPT_HTTPHEADER     => [
            'Accept: application/json',
            'Content-Type: application/json',
            'api-key: ' . BREVO_API_KEY,
        ],
        CURLOPT_TIMEOUT        => 15,
    ]);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($curlError) {
        error_log("[EMAIL] Erro curl: $curlError");
        return false;
    }

    if ($httpCode >= 200 && $httpCode < 300) {
        error_log("[EMAIL] Enviado com sucesso para: $destinatario (HTTP $httpCode)");
        return true;
    }

    error_log("[EMAIL] Falhou (HTTP $httpCode): $response");
    return false;
}

/**
 * Gera o template HTML base para emails
 */
function emailTemplate($titulo, $conteudo) {
    return '
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="UTF-8">
        <style>
            body { font-family: Arial, sans-serif; background-color: #f5f5f5; margin: 0; padding: 20px; }
            .container { max-width: 600px; margin: 0 auto; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
            .header { background: linear-gradient(135deg, #2E7D32, #4CAF50); padding: 30px; text-align: center; }
            .header h1 { color: white; margin: 0; font-size: 24px; }
            .header p { color: rgba(255,255,255,0.9); margin: 5px 0 0; font-size: 14px; }
            .content { padding: 30px; }
            .content h2 { color: #2E7D32; margin-top: 0; }
            .info-box { background: #E8F5E9; border-left: 4px solid #2E7D32; padding: 15px; margin: 15px 0; border-radius: 0 8px 8px 0; }
            .footer { background: #f5f5f5; padding: 20px; text-align: center; font-size: 12px; color: #888; }
            .code-box { background: #FFF3E0; border: 2px dashed #FF9800; padding: 20px; text-align: center; margin: 20px 0; border-radius: 8px; }
            .code-box .code { font-size: 28px; font-weight: bold; color: #E65100; letter-spacing: 3px; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Conecta-te</h1>
                <p>' . htmlspecialchars($titulo) . '</p>
            </div>
            <div class="content">
                ' . $conteudo . '
            </div>
            <div class="footer">
                <p>Este é um email automático. Para questões, responda a este email.</p>
                <p>&copy; ' . date('Y') . ' Conecta-te - Plataforma de Voluntariado</p>
            </div>
        </div>
    </body>
    </html>';
}

/**
 * Email para resgate de produto físico (enviado ao utilizador)
 */
function emailResgateProduto($nomeUtilizador, $nomeRecompensa, $pontosGastos, $moradaEnvio) {
    $conteudo = '
        <h2>Resgate Confirmado!</h2>
        <p>Olá <strong>' . htmlspecialchars($nomeUtilizador) . '</strong>,</p>
        <p>O seu resgate foi processado com sucesso!</p>

        <div class="info-box">
            <strong>Recompensa:</strong> ' . htmlspecialchars($nomeRecompensa) . '<br>
            <strong>Pontos utilizados:</strong> ' . $pontosGastos . ' pontos<br>
            <strong>Morada de envio:</strong> ' . htmlspecialchars($moradaEnvio) . '
        </div>

        <p>A sua recompensa será enviada para a morada indicada num prazo de <strong>15 dias úteis</strong>.</p>

        <p style="color: #E65100;"><strong>Importante:</strong> Se a morada indicada não estiver correta, por favor responda a este email com a morada corrigida.</p>

        <p>Obrigado por fazer parte da comunidade Conecta-te!</p>';

    return emailTemplate('Resgate de Recompensa', $conteudo);
}

/**
 * Email para resgate de voucher/experiência digital (enviado ao utilizador)
 */
function emailResgateDigital($nomeUtilizador, $nomeRecompensa, $pontosGastos, $codigo) {
    $conteudo = '
        <h2>Resgate Confirmado!</h2>
        <p>Olá <strong>' . htmlspecialchars($nomeUtilizador) . '</strong>,</p>
        <p>O seu resgate foi processado com sucesso!</p>

        <div class="info-box">
            <strong>Recompensa:</strong> ' . htmlspecialchars($nomeRecompensa) . '<br>
            <strong>Pontos utilizados:</strong> ' . $pontosGastos . ' pontos
        </div>

        <div class="code-box">
            <p style="margin: 0 0 10px; color: #666;">O seu código de resgate:</p>
            <div class="code">' . htmlspecialchars($codigo) . '</div>
        </div>

        <p>Guarde este código. Poderá utilizá-lo conforme as instruções da recompensa.</p>

        <p>Obrigado por fazer parte da comunidade Conecta-te!</p>';

    return emailTemplate('Resgate de Recompensa', $conteudo);
}

/**
 * Email de notificação ao admin
 */
function emailNotificacaoAdmin($nomeUtilizador, $emailUtilizador, $nomeRecompensa, $pontosGastos, $moradaEnvio = null, $codigo = null) {
    $tipo = $moradaEnvio ? 'Produto Físico' : 'Digital (Voucher/Experiência)';

    $conteudo = '
        <h2>Novo Resgate de Recompensa</h2>
        <p>Um utilizador resgatou uma recompensa:</p>

        <div class="info-box">
            <strong>Utilizador:</strong> ' . htmlspecialchars($nomeUtilizador) . '<br>
            <strong>Email:</strong> ' . htmlspecialchars($emailUtilizador) . '<br>
            <strong>Recompensa:</strong> ' . htmlspecialchars($nomeRecompensa) . '<br>
            <strong>Tipo:</strong> ' . $tipo . '<br>
            <strong>Pontos gastos:</strong> ' . $pontosGastos . ' pontos';

    if ($moradaEnvio) {
        $conteudo .= '<br><strong>Morada de envio:</strong> ' . htmlspecialchars($moradaEnvio);
    }
    if ($codigo) {
        $conteudo .= '<br><strong>Código gerado:</strong> ' . htmlspecialchars($codigo);
    }

    $conteudo .= '
        </div>

        <p>Data: ' . date('d/m/Y H:i') . '</p>';

    return emailTemplate('Novo Resgate - Administração', $conteudo);
}
