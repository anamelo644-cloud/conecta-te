<?php
/**
 * Computa a base URL da API dinamicamente.
 * Usa __DIR__ (caminho do ficheiro no disco) e DOCUMENT_ROOT
 * para derivar o caminho web, sem depender de SCRIPT_NAME.
 * Funciona quer o ficheiro esteja em /conecta_te_api ou /conectateapp.
 */
if (!isset($baseApiUrl)) {
    $__proto = (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off' && $_SERVER['HTTPS'] !== '') ? 'https' : 'http';
    $__host  = isset($_SERVER['HTTP_HOST']) ? $_SERVER['HTTP_HOST'] : 'localhost';
    $__root  = isset($_SERVER['DOCUMENT_ROOT']) ? rtrim(str_replace('\\', '/', $_SERVER['DOCUMENT_ROOT']), '/') : '';
    $__dir   = rtrim(str_replace('\\', '/', __DIR__), '/');
    $__path  = ($__root !== '' && strpos($__dir, $__root) === 0) ? substr($__dir, strlen($__root)) : '';
    $baseApiUrl = $__proto . '://' . $__host . $__path;
}
