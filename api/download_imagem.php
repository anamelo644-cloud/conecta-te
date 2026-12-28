<?php
/**
 * ========================================
 * CONECTA-TE API - Transferência de Imagem
 * ========================================
 * Endpoint: download_imagem.php
 * Método: GET
 * Parâmetros: caminho (ex: uploads/conteudos/ficheiro.jpg)
 * Descrição: Serve imagem local com Content-Disposition: attachment
 */

header("Access-Control-Allow-Origin: *");

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    exit('Método não permitido.');
}

$caminho = $_GET['caminho'] ?? '';

if (empty($caminho)) {
    http_response_code(400);
    exit('Caminho não especificado.');
}

// Segurança: apenas permitir ficheiros dentro de uploads/
$baseDir  = realpath(__DIR__ . '/uploads');
$fullPath = realpath(__DIR__ . '/' . ltrim($caminho, '/'));

if (!$fullPath || !$baseDir || strpos($fullPath, $baseDir) !== 0) {
    http_response_code(403);
    exit('Acesso não permitido.');
}

if (!is_file($fullPath)) {
    http_response_code(404);
    exit('Ficheiro não encontrado.');
}

$finfo = finfo_open(FILEINFO_MIME_TYPE);
$mime  = finfo_file($finfo, $fullPath);
finfo_close($finfo);

$mimePermitidos = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
if (!in_array($mime, $mimePermitidos)) {
    http_response_code(403);
    exit('Tipo de ficheiro não permitido.');
}

$nomeFicheiro = basename($fullPath);

header('Content-Type: ' . $mime);
header('Content-Disposition: attachment; filename="' . $nomeFicheiro . '"');
header('Content-Length: ' . filesize($fullPath));
header('Cache-Control: no-cache, must-revalidate');
readfile($fullPath);
exit();
