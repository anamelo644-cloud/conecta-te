<?php
/**
 * Confirma com as chaves públicas da Google que o login é verdadeiro.
 * A app envia o ID token do Firebase; os dados do utilizador vêm desse token,
 * nunca do que a app escreve no pedido.
 */

define('FIREBASE_PROJECT_ID', 'o-teu-projeto-firebase');
define('FIREBASE_CERTS_URL', 'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com');

function base64UrlDecode($texto) {
    return base64_decode(strtr($texto, '-_', '+/'), true);
}

/**
 * Obter os certificados públicos da Google (id da chave => certificado)
 */
function obterCertificadosGoogle() {
    $ch = curl_init(FIREBASE_CERTS_URL);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 10);
    $resposta = curl_exec($ch);
    $codigo = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    if ($resposta === false || $codigo !== 200) {
        return null;
    }
    return json_decode($resposta, true);
}

/**
 * Validar o ID token e devolver ['google_id', 'email', 'nome'].
 * Termina o pedido com erro se o token não for válido.
 */
function exigirLoginGoogle($idToken) {
    if (!is_string($idToken) || $idToken === '') {
        sendError("Atualiza a aplicação para entrar com o Google.", 401);
    }

    $invalido = "Login com Google inválido. Tenta novamente.";

    $partes = explode('.', $idToken);
    if (count($partes) !== 3) {
        sendError($invalido, 401);
    }

    $cabecalho = json_decode((string)base64UrlDecode($partes[0]), true);
    $dados = json_decode((string)base64UrlDecode($partes[1]), true);
    $assinatura = base64UrlDecode($partes[2]);

    if (!is_array($cabecalho) || !is_array($dados) || !$assinatura
        || ($cabecalho['alg'] ?? '') !== 'RS256' || !is_string($cabecalho['kid'] ?? null)) {
        sendError($invalido, 401);
    }

    $certificados = obterCertificadosGoogle();
    if (!is_array($certificados)) {
        logError("Não foi possível obter os certificados da Google");
        sendError("Não foi possível confirmar o login com o Google. Tenta mais tarde.", 503);
    }

    $certificado = $certificados[$cabecalho['kid']] ?? null;
    $chave = $certificado ? openssl_pkey_get_public($certificado) : false;
    if (!$chave || openssl_verify($partes[0] . '.' . $partes[1], $assinatura, $chave, OPENSSL_ALGO_SHA256) !== 1) {
        sendError($invalido, 401);
    }

    $agora = time();
    $margem = 60; // Segundos de tolerância entre relógios
    $valido = ($dados['aud'] ?? '') === FIREBASE_PROJECT_ID
        && ($dados['iss'] ?? '') === 'https://securetoken.google.com/' . FIREBASE_PROJECT_ID
        && ($dados['exp'] ?? 0) > $agora - $margem
        && ($dados['iat'] ?? PHP_INT_MAX) <= $agora + $margem
        && !empty($dados['sub'])
        && !empty($dados['email'])
        && ($dados['email_verified'] ?? false) === true
        && ($dados['firebase']['sign_in_provider'] ?? '') === 'google.com';

    if (!$valido) {
        sendError($invalido, 401);
    }

    return [
        'google_id' => $dados['sub'],
        'email' => $dados['email'],
        'nome' => $dados['name'] ?? ''
    ];
}
